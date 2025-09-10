import { registerPlugin } from "@capacitor/core";

import type { DoubleTapFixPlugin } from "./definitions";

const DoubleTapFix = registerPlugin<DoubleTapFixPlugin>("DoubleTapFix", {
  web: () => import("./web").then((m) => new m.DoubleTapFixWeb()),
});

export * from "./definitions";
export { DoubleTapFix };
