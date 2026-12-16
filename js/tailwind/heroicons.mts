/* eslint-disable @typescript-eslint/unbound-method -- Tailwind plugin API */
import fs from "fs";
import path from "path";
import plugin from "tailwindcss/plugin";

export default plugin(({ matchComponents, theme }) => {
  const iconsDir = path.resolve(
    import.meta.dirname,
    "../../deps/heroicons/optimized",
  );
  const values: Record<string, string> = {};
  const spacingByPath = new Map<string, string>();
  const icons = [
    { suffix: "", directory: "24/outline", spacing: "6" },
    { suffix: "-solid", directory: "24/solid", spacing: "6" },
    { suffix: "-mini", directory: "20/solid", spacing: "5" },
    { suffix: "-micro", directory: "16/solid", spacing: "4" },
  ];

  icons.forEach(({ suffix, directory, spacing }) => {
    const iconDirectory = path.join(iconsDir, directory);
    fs.readdirSync(iconDirectory).forEach((file) => {
      const fullPath = path.join(iconDirectory, file);
      const name = path.basename(file, ".svg") + suffix;
      // eslint-disable-next-line better-mutation/no-mutation -- build the icon lookup
      values[name] = fullPath;
      spacingByPath.set(fullPath, spacing);
    });
  });

  matchComponents(
    {
      hero: (fullPath: string) => {
        const spacing = spacingByPath.get(fullPath);
        if (spacing === undefined) {
          throw new Error(`Unknown Heroicon path: ${fullPath}`);
        }
        const content = fs
          .readFileSync(fullPath, "utf8")
          .replace(/\r?\n|\r/g, "");
        const size = theme(`spacing.${spacing}`) as string;
        const mask = `url('data:image/svg+xml;utf8,${content}')`;
        return {
          "-webkit-mask": mask,
          mask,
          "mask-repeat": "no-repeat",
          "background-color": "currentColor",
          "vertical-align": "middle",
          display: "inline-block",
          width: size,
          height: size,
        };
      },
    },
    { values },
  );
});
