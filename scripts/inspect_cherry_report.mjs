import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

const input = await FileBlob.load(
  "outputs/019f7c3c-3e70-73c1-9933-2c4dc88f3bec/Cherry_Luxe_Furniture_Rebuild_v2_Review.xlsx",
);
const workbook = await SpreadsheetFile.importXlsx(input);
const overview = await workbook.inspect({
  kind: "sheet,drawing",
  include: "name,index,address,drawingType,anchor",
  maxChars: 12000,
});
console.log(JSON.stringify(overview, null, 2));
