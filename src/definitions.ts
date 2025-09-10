export interface DoubleTapFixPlugin {
  /**
   * Enable the double-tap magnifier fix
   */
  enable(): Promise<void>;

  /**
   * Disable the double-tap magnifier fix
   */
  disable(): Promise<void>;

  /**
   * Check if the fix is currently enabled
   */
  isEnabled(): Promise<{ enabled: boolean }>;
}
