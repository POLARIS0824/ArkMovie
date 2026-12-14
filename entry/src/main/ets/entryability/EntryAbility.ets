import { Configuration, ConfigurationConstant, UIAbility } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { WindowInsets } from '../common/WindowInsets';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  private mainWindow: window.Window | undefined = undefined;

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'ArkMovie', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      this.mainWindow = windowStage.getMainWindowSync();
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
    this.applySystemBars(newConfig.colorMode);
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
