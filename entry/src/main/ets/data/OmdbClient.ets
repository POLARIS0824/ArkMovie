import { http } from '@kit.NetworkKit';
import { OMDB_BASE_URL } from './ApiConfig';
import { MAX_SEARCH_PAGE, MovieDetail, MovieRating, MovieSource, MovieSummary, SearchResult } from '../model/MovieModels';

interface MoviePayload {
  imdbID?: string;
  Title?: string;
  Year?: string;
  Poster?: string;
  Type?: string;
}

interface RatingPayload {
  Source?: string;
  Value?: string;
}

interface SearchPayload {
  Response?: string;
  Error?: string;
  Search?: MoviePayload[];
  totalResults?: string;
}

interface DetailPayload extends MoviePayload {
  Response?: string;
  Error?: string;
  Plot?: string;
  Director?: string;
  Actors?: string;
  Writer?: string;
  Genre?: string;
  Runtime?: string;
  Released?: string;
  Language?: string;
  Country?: string;
  Awards?: string;
  Rated?: string;
  imdbRating?: string;
  imdbVotes?: string;
  BoxOffice?: string;
  Ratings?: RatingPayload[];
}

function text(value: string | undefined): string {
  return typeof value === 'string' && value !== 'N/A' ? value.trim() : '';
}

function toMovie(payload: MoviePayload): MovieSummary {
  const poster = text(payload.Poster);
  return new MovieSummary(text(payload.imdbID), text(payload.Title) || '未命名影片', text(payload.Year),
    /^https?:\/\//.test(poster) ? poster : '', text(payload.Type) || 'movie');
}

function businessError(message: string | undefined): Error {
  const raw = text(message);
  const lower = raw.toLowerCase();
  if (lower.includes('api key') || lower.includes('apikey')) {
    return new Error('API Key 无效或尚未激活，请检查构建配置中的 OMDB_API_KEY。');
  }
  if (lower.includes('limit')) {
    return new Error('今日请求额度已用完，请稍后重试或使用自己的 API Key。');
  }
  if (lower.includes('too many')) {
    return new Error('结果太多，请输入更完整的英文片名。');
  }
  return new Error(raw || '电影服务暂时不可用，请稍后重试。');
}

// Parse at the boundary: JSON fields and N/A values never leak into UI state.
export function parseSearchResponse(body: string): SearchResult {
  let payload: SearchPayload;
  try {
    payload = JSON.parse(body) as SearchPayload;
  } catch (_) {
    throw new Error('电影服务返回了无法解析的数据，请重试。');
  }
  if (!payload || typeof payload.Response !== 'string') {
    throw new Error('电影服务返回的数据格式不正确。');
  }
  if (payload.Response !== 'True') {
    if (text(payload.Error).toLowerCase().includes('not found')) {
      return new SearchResult([], 0);
    }
    throw businessError(payload.Error);
  }
  if (!Array.isArray(payload.Search)) {
    throw new Error('电影服务未返回有效的影片列表。');
  }
  const movies: MovieSummary[] = [];
  const ids: Set<string> = new Set<string>();
  payload.Search.forEach((item: MoviePayload) => {
    if (!item || typeof item.imdbID !== 'string' || !/^tt\d+$/.test(item.imdbID)) {
      return;
    }
    const movie = toMovie(item);
    if (!ids.has(movie.imdbID)) {
      ids.add(movie.imdbID);
      movies.push(movie);
    }
  });
  const total = Number(payload.totalResults);
  return new SearchResult(movies, Number.isFinite(total) && total >= 0 ? total : movies.length);
}

export function parseDetailResponse(body: string): MovieDetail {
  let payload: DetailPayload;
  try {
    payload = JSON.parse(body) as DetailPayload;
  } catch (_) {
    throw new Error('影片详情解析失败，请重试。');
  }
  if (!payload || typeof payload.Response !== 'string') {
    throw new Error('电影服务返回的数据格式不正确。');
  }
  if (payload.Response !== 'True') {
    throw businessError(payload.Error);
  }
  if (!/^tt\d+$/.test(text(payload.imdbID))) {
    throw new Error('电影服务返回了无效的影片编号。');
  }
  const detail = new MovieDetail();
  detail.movie = toMovie(payload);
  detail.plot = text(payload.Plot);
  detail.director = text(payload.Director);
  detail.actors = text(payload.Actors);
  detail.writer = text(payload.Writer);
  detail.genre = text(payload.Genre);
  detail.runtime = text(payload.Runtime);
  detail.released = text(payload.Released);
  detail.language = text(payload.Language);
  detail.country = text(payload.Country);
  detail.awards = text(payload.Awards);
  detail.rated = text(payload.Rated);
  detail.imdbRating = text(payload.imdbRating);
  detail.imdbVotes = text(payload.imdbVotes);
  detail.boxOffice = text(payload.BoxOffice);
  if (Array.isArray(payload.Ratings)) {
    payload.Ratings.forEach((rating: RatingPayload) => {
      if (rating && text(rating.Source) && text(rating.Value)) {
        detail.ratings.push(new MovieRating(text(rating.Source), text(rating.Value)));
      }
    });
  }
  return detail;
}

export class OmdbClient implements MovieSource {
  private apiKey: string;

  constructor(apiKey: string) {
    this.apiKey = apiKey;
  }

  async search(keyword: string, page: number): Promise<SearchResult> {
    if (page < 1 || page > MAX_SEARCH_PAGE) {
      throw new Error('请求页码超出电影服务支持的范围。');
    }
    const query = `s=${encodeURIComponent(keyword.trim())}&type=movie&page=${page}`;
    return parseSearchResponse(await this.request(query));
  }

  async detail(imdbID: string): Promise<MovieDetail> {
    return parseDetailResponse(await this.request(`i=${encodeURIComponent(imdbID)}&plot=full`));
  }

  private async request(query: string): Promise<string> {
    if (!this.apiKey.trim()) {
      throw new Error('请先在 entry/build-profile.json5 的 buildProfileFields 中填写已激活的 OMDb API Key。');
    }
    const request = http.createHttp();
    let response: http.HttpResponse;
    try {
      response = await request.request(`${OMDB_BASE_URL}?apikey=${encodeURIComponent(this.apiKey)}&r=json&${query}`, {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 15000,
        readTimeout: 20000
      });
    } catch (_) {
      throw new Error('连接电影服务失败，请检查网络后重试。');
    } finally {
      request.destroy();
    }
    if (response.responseCode === 401) {
      throw businessError('Invalid API key');
    }
    if (response.responseCode < 200 || response.responseCode >= 300) {
      throw new Error(`电影服务暂时不可用（HTTP ${response.responseCode}），请稍后重试。`);
    }
    if (typeof response.result !== 'string') {
      throw new Error('电影服务返回了不支持的数据格式。');
    }
    return response.result;
  }
}
