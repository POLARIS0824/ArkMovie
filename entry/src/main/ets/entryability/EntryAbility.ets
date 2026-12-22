import { Configuration, ConfigurationConstant, UIAbility } from '@kit.AbilityKit';
import { deviceInfo } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { display, window } from '@kit.ArkUI';
import { WindowInsets } from '../common/WindowInsets';

const DOMAIN = 0x0000;
const DESKTOP_WINDOW_WIDTH_VP: number = 1120;
const DESKTOP_WINDOW_HEIGHT_VP: number = 760;

export default class EntryAbility extends UIAbility {
  private mainWindow: window.Window | undefined = undefined;

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'ArkMovie', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      this.mainWindow = windowStage.getMainWindowSync();
      if (deviceInfo.deviceType === '2in1') {
        this.setupDesktopWindow(this.mainWindow);
        return;
      }
      try {
        this.mainWindow.setWindowLayoutFullScreen(true);
        this.applySystemBars(this.context.config.colorMode);
        const avoid = this.mainWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
        WindowInsets.topPx = avoid.topRect.height;
        WindowInsets.bottomPx = avoid.bottomRect.height;
      } catch (err) {
        hilog.error(DOMAIN, 'ArkMovie', 'Window setup failed: %{public}s', JSON.stringify(err));
      }
    });
  }

  onConfigurationUpdate(newConfig: Configuration): void {
    if (deviceInfo.deviceType === '2in1') {
      return;
    }
    this.applySystemBars(newConfig.colorMode);
  }

  private setupDesktopWindow(mainWindow: window.Window): void {
    // 2in1 runs in a decorated free window with its own title bar, so edge-to-edge phone insets do not apply.
    WindowInsets.topPx = 0;
    WindowInsets.bottomPx = 0;
    try {
      const screen = display.getDefaultDisplaySync();
      const density = screen.densityPixels > 0 ? screen.densityPixels : 1;
      const width = Math.min(Math.round(DESKTOP_WINDOW_WIDTH_VP * density), Math.floor(screen.width * 0.9));
      const height = Math.min(Math.round(DESKTOP_WINDOW_HEIGHT_VP * density), Math.floor(screen.height * 0.9));
      if (width <= 0 || height <= 0) {
        return;
      }
      mainWindow.resize(width, height).then(() => {
        const x = Math.max(0, Math.floor((screen.width - width) / 2));
        const y = Math.max(0, Math.floor((screen.height - height) / 2));
        return mainWindow.moveWindowTo(x, y);
      }).catch((err: Error) => {
        hilog.warn(DOMAIN, 'ArkMovie', 'Desktop window placement skipped: %{public}s', JSON.stringify(err));
      });
    } catch (err) {
      hilog.warn(DOMAIN, 'ArkMovie', 'Desktop window setup skipped: %{public}s', JSON.stringify(err));
    }
  }

  private applySystemBars(colorMode: ConfigurationConstant.ColorMode | undefined): void {
    if (!this.mainWindow) {
      return;
    }
    const content = colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK ? '#FFFFFFFF' : '#FF000000';
    try {
      this.mainWindow.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        statusBarContentColor: content,
        navigationBarContentColor: content
      });
    } catch (err) {
      hilog.error(DOMAIN, 'ArkMovie', 'System bar setup failed: %{public}s', JSON.stringify(err));
    }
  }
}
