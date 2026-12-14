export const MAX_SEARCH_PAGE: number = 100;

export class MovieSummary {
  imdbID: string;
  title: string;
  year: string;
  poster: string;
  type: string;

  constructor(imdbID: string = '', title: string = '', year: string = '', poster: string = '', type: string = 'movie') {
    this.imdbID = imdbID;
    this.title = title;
    this.year = year;
    this.poster = poster;
    this.type = type;
  }
}

export class MovieRating {
  source: string;
  value: string;

  constructor(source: string, value: string) {
    this.source = source;
    this.value = value;
  }
}

export class MovieDetail {
  movie: MovieSummary = new MovieSummary();
  plot: string = '';
  director: string = '';
  actors: string = '';
  writer: string = '';
  genre: string = '';
  runtime: string = '';
  released: string = '';
  language: string = '';
  country: string = '';
  awards: string = '';
  rated: string = '';
  imdbRating: string = '';
  imdbVotes: string = '';
  boxOffice: string = '';
  ratings: MovieRating[] = [];
}

export class SearchResult {
  movies: MovieSummary[];
  total: number;

  constructor(movies: MovieSummary[], total: number) {
    this.movies = movies;
    this.total = total;
  }
}

export class HistoryRecord extends MovieSummary {
  viewedAt: number;

  constructor(movie: MovieSummary, viewedAt: number) {
    super(movie.imdbID, movie.title, movie.year, movie.poster, movie.type);
    this.viewedAt = viewedAt;
  }
}

export interface MovieSource {
  search(keyword: string, page: number): Promise<SearchResult>;
  detail(imdbID: string): Promise<MovieDetail>;
}

export interface HistoryStorage {
  record(movie: MovieSummary, viewedAt: number): Promise<void>;
  all(): Promise<HistoryRecord[]>;
  clear(): Promise<void>;
}

export function readableError(error: Error, fallback: string): string {
  return error.message && error.message.trim().length > 0 ? error.message : fallback;
}

export function formatViewedAt(timestamp: number): string {
  const date = new Date(timestamp);
  const month = (date.getMonth() + 1).toString().padStart(2, '0');
  const day = date.getDate().toString().padStart(2, '0');
  const hours = date.getHours().toString().padStart(2, '0');
  const minutes = date.getMinutes().toString().padStart(2, '0');
  return `${date.getFullYear()}.${month}.${day}  ${hours}:${minutes}`;
}
