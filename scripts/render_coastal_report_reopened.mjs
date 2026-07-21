import fs from "node:fs/promises";
import path from "node:path";
import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

const workspace = process.cwd();
const outputDir = path.join(
  workspace,
  "outputs",
  "019f7e33-7a04-7653-b05b-2402476d0160",
);
const workbookPath = path.join(outputDir, "Coastal_Teal_Furniture_Rebuild_Review.xlsx");
const renderDir = path.join(outputDir, "renders_reopened");
await fs.mkdir(renderDir, { recursive: true });
const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(workbookPath));

for (const sheetName of [
  "Executive Review",
  "Furniture Audit",
  "Hero Variant Review",
  "Normalization QA",
  "Material Library",
  "Source Coverage",
  "Palette & Lighting",
  "Screenshots",
]) {
  const preview = await workbook.render({
    sheetName,
    autoCrop: "all",
    scale: 1,
    format: "png",
  });
  const renderName = `${sheetName.toLowerCase().replaceAll(/[^a-z0-9]+/g, "_")}.png`;
  await fs.writeFile(
    path.join(renderDir, renderName),
    new Uint8Array(await preview.arrayBuffer()),
  );
}
console.log(renderDir);
