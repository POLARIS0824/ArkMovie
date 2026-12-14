import { MovieSummary } from './MovieModels';

export abstract class SearchState {
}

export class SearchIdle extends SearchState {
}

export class SearchLoading extends SearchState {
}

export class SearchEmpty extends SearchState {
}

export class SearchFailed extends SearchState {
  readonly message: string;

  constructor(message: string) {
    super();
    this.message = message;
  }
}

export class SearchReady extends SearchState {
  readonly movies: MovieSummary[];
  readonly total: number;

  constructor(movies: MovieSummary[], total: number) {
    super();
    this.movies = movies;
    this.total = total;
  }
}

export abstract class PageState {
}

export class PageIdle extends PageState {
}

export class PageLoading extends PageState {
}

export class PageFailed extends PageState {
  readonly message: string;

  constructor(message: string) {
    super();
    this.message = message;
  }
}

export class PageDone extends PageState {
}
