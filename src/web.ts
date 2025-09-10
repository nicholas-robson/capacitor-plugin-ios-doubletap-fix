import { WebPlugin } from "@capacitor/core";

import type { DoubleTapFixPlugin } from "./definitions";

export class DoubleTapFixWeb extends WebPlugin implements DoubleTapFixPlugin {
  async enable(): Promise<void> {
    console.log("DoubleTapFix: Web platform does not require magnifier fix");
  }

  async disable(): Promise<void> {
    console.log("DoubleTapFix: Web platform does not require magnifier fix");
  }

  async isEnabled(): Promise<{ enabled: boolean }> {
    return { enabled: false };
  }
}
