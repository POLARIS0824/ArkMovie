// Shared desktop / 2in1 layout constants. Phone portrait stays on the compact layout below the breakpoint.
export const WIDE_BREAKPOINT_VP: number = 840;
export const DESKTOP_CONTENT_MAX_WIDTH: number = 1040;
export const DESKTOP_SIDEBAR_WIDTH: number = 220;
export const RESULT_COLUMNS: number = 2;

export function widthToVp(width: Length): number {
  if (typeof width === 'number') {
    return width;
  }
  if (typeof width === 'string') {
    const parsed = parseFloat(width);
    return Number.isNaN(parsed) ? 0 : parsed;
  }
  return 0;
}
