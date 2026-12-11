/* eslint-disable @typescript-eslint/unbound-method -- Tailwind plugin API */
import { default as flattenColorPalette } from "tailwindcss/lib/util/flattenColorPalette";
import plugin from "tailwindcss/plugin";

export default plugin(({ matchUtilities, theme }) => {
  const colors = flattenColorPalette(
    theme("colors") as Record<string, string | Record<string, string>>,
  );
  const values: Record<string, string> = {};

  for (const [name, color] of Object.entries(colors)) {
    const rgb =
      /^rgb\((var\(--[a-zA-Z0-9-]+\))(?:\s*\/\s*<alpha-value>)?\)$/.exec(color);
    const variable = /^(var\(--[a-zA-Z0-9-]+\))$/.exec(color);
    const hex = /^#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(color);

    if (rgb) {
      values[name] = rgb[1];
    } else if (variable) {
      values[name] = variable[1];
    } else if (hex) {
      values[name] = hex
        .slice(1)
        .map((channel) => parseInt(channel, 16))
        .join(" ");
    }
  }

  matchUtilities(
    { "branch-color": (value) => ({ "--color-branch": value }) },
    { values, type: ["color"] },
  );
});
