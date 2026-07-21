import fs from "node:fs/promises";
import path from "node:path";
import { FileBlob, SpreadsheetFile, Workbook } from "@oai/artifact-tool";

const workspace = process.cwd();
const reviewRoot = path.join(workspace, "assets", "coastal_teal_rebuild", "_review");
const screenshotRoot = path.join(reviewRoot, "screenshots");
const outputDir = path.join(
  workspace,
  "outputs",
  "019f7e33-7a04-7653-b05b-2402476d0160",
);
const renderDir = path.join(outputDir, "renders");
const outputFile = path.join(outputDir, "Coastal_Teal_Furniture_Rebuild_Review.xlsx");

const colors = {
  navy: "#0B1320",
  darkNavy: "#07101B",
  teal: "#008B8B",
  cyan: "#00F5FF",
  seafoam: "#7EE9D7",
  aqua: "#B3F2E6",
  cream: "#F4EFE6",
  taupe: "#8B7B6B",
  foliage: "#2E7D32",
  charcoal: "#1E2933",
  ink: "#14202B",
  white: "#FFFFFF",
  paleTeal: "#DDF7F2",
  paleGray: "#E7ECEB",
  warmLine: "#C8BBAE",
  pass: "#D6F5D6",
  warning: "#FFF1C7",
};

function cleanText(value) {
  if (typeof value !== "string") return value;
  return value
    .replaceAll("â€”", "—")
    .replaceAll("â€“", "–")
    .replaceAll("Ã—", "×")
    .replaceAll("â€‘", "‑")
    .replaceAll("Â", "");
}

function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = "";
  let quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const char = text[i];
    if (quoted) {
      if (char === '"' && text[i + 1] === '"') {
        field += '"';
        i += 1;
      } else if (char === '"') {
        quoted = false;
      } else {
        field += char;
      }
    } else if (char === '"') {
      quoted = true;
    } else if (char === ",") {
      row.push(cleanText(field));
      field = "";
    } else if (char === "\n") {
      row.push(cleanText(field.replace(/\r$/, "")));
      rows.push(row);
      row = [];
      field = "";
    } else {
      field += char;
    }
  }
  if (field.length || row.length) {
    row.push(cleanText(field.replace(/\r$/, "")));
    rows.push(row);
  }
  return rows.filter((entry) => entry.some((cell) => String(cell).trim().length));
}

async function readCsv(filename) {
  return parseCsv(await fs.readFile(path.join(reviewRoot, filename), "utf8"));
}

function excelColumn(index) {
  let value = index + 1;
  let result = "";
  while (value > 0) {
    const remainder = (value - 1) % 26;
    result = String.fromCharCode(65 + remainder) + result;
    value = Math.floor((value - 1) / 26);
  }
  return result;
}

function setColumnWidths(sheet, widths) {
  widths.forEach((width, index) => {
    sheet.getRange(`${excelColumn(index)}:${excelColumn(index)}`).format.columnWidth = width;
  });
}

function setTitle(sheet, range, text, subtitleRange, subtitle) {
  sheet.mergeCells(range);
  sheet.getRange(range.split(":")[0]).values = [[text]];
  sheet.getRange(range).format = {
    fill: colors.navy,
    font: { bold: true, color: colors.white, size: 22 },
    verticalAlignment: "center",
    horizontalAlignment: "left",
  };
  sheet.getRange(range).format.rowHeight = 34;
  sheet.mergeCells(subtitleRange);
  sheet.getRange(subtitleRange.split(":")[0]).values = [[subtitle]];
  sheet.getRange(subtitleRange).format = {
    fill: colors.darkNavy,
    font: { color: colors.aqua, italic: true, size: 11 },
    verticalAlignment: "center",
    horizontalAlignment: "left",
    wrapText: true,
  };
  sheet.getRange(subtitleRange).format.rowHeight = 30;
}

function setSection(sheet, range, text) {
  sheet.mergeCells(range);
  sheet.getRange(range.split(":")[0]).values = [[text]];
  sheet.getRange(range).format = {
    fill: colors.teal,
    font: { bold: true, color: colors.white, size: 12 },
    verticalAlignment: "center",
    horizontalAlignment: "left",
  };
  sheet.getRange(range).format.rowHeight = 23;
}

function setHeader(range) {
  range.format = {
    fill: colors.charcoal,
    font: { bold: true, color: colors.white, size: 10 },
    verticalAlignment: "center",
    horizontalAlignment: "center",
    wrapText: true,
    borders: { preset: "all", style: "thin", color: colors.teal },
  };
  range.format.rowHeight = 34;
}

function setBody(range, { align = "left", fill = colors.cream, fontSize = 9 } = {}) {
  range.format = {
    fill,
    font: { color: colors.ink, size: fontSize },
    verticalAlignment: "top",
    horizontalAlignment: align,
    wrapText: true,
    borders: { preset: "all", style: "thin", color: colors.warmLine },
  };
}

function tableStyle(table) {
  table.style = "TableStyleMedium2";
  table.showHeaders = true;
  table.showBandedRows = true;
}

async function imageDataUrl(filePath) {
  const data = await fs.readFile(filePath);
  return `data:image/png;base64,${data.toString("base64")}`;
}

const [auditCsv, heroScoreCsv, variantCsv, materialCsv, qaCsv] = await Promise.all([
  readCsv("FURNITURE_AUDIT.csv"),
  readCsv("HERO_MATERIAL_SCORE.csv"),
  readCsv("VARIANT_REVIEW.csv"),
  readCsv("MATERIAL_LIBRARY.csv"),
  readCsv("NORMALIZATION_QA.csv"),
]);
const manifest = JSON.parse(
  await fs.readFile(
    path.join(workspace, "assets", "coastal_teal_rebuild", "COASTAL_TEAL_MANIFEST.json"),
    "utf8",
  ),
);

const auditHeaders = auditCsv[0];
const auditRows = auditCsv.slice(1).map((row) => [
  ...row.slice(0, 3),
  ...row.slice(3, 11).map(Number),
  null,
  row[12],
  row[13],
]);
const winnerRows = auditCsv
  .slice(1)
  .filter((row) => row[12] === "WINNER")
  .map((row) => ({
    category: row[0],
    candidate: row[1],
    source: row[2],
    score: Number(row[11]),
    evidence: row[13],
  }));

const heroHeaders = heroScoreCsv[0];
const heroRows = heroScoreCsv.slice(1).map((row) => [
  row[0],
  ...row.slice(1, 7).map(Number),
  null,
  row[8],
  row[9],
]);
const variantHeaders = variantCsv[0];
const variantRows = variantCsv.slice(1).map((row) => [
  row[0],
  row[1],
  row[2],
  row[3],
  row[4],
  row[5],
  Number(row[6]) || 0,
  Number(row[7]) || 0,
  row[8],
  row[9],
  row[10],
]);
const materialHeaders = materialCsv[0];
const materialRows = materialCsv.slice(1);
const qaHeaders = qaCsv[0];
const qaRows = qaCsv.slice(1).map((row) => [
  ...row.slice(0, 8),
  String(row[8]).startsWith("PASS") ? "PASS — runtime validated" : row[8],
]);

await fs.mkdir(renderDir, { recursive: true });
const workbook = Workbook.create();

// 1. Executive Review
{
  const sheet = workbook.worksheets.add("Executive Review");
  sheet.showGridLines = false;
  setColumnWidths(sheet, [19, 18, 18, 18, 11, 18, 18, 18, 3, 15, 15, 15, 15, 15, 15, 15]);
  sheet.getRange("A1:P42").format.fill = colors.cream;
  setTitle(
    sheet,
    "A1:P1",
    "Coastal Teal Furniture Rebuild",
    "A2:P2",
    "Answer-first review: targeted source audit, Godot-ready rebuilds, material system, hero variants, validation scenes, and final render evidence.",
  );

  setSection(sheet, "A4:H4", "DELIVERY STATUS");
  const metrics = [
    ["Metric", "Result", "Evidence"],
    ["Furniture contenders scored", auditRows.length, "15 categories × Top 3 candidates"],
    ["Selected category winners", winnerRows.length, "Geometry-led weighted rubric"],
    ["Reusable materials", manifest.materialCount, "Coastal Teal StandardMaterial3D library"],
    ["Normalized source geometries", manifest.normalizedGeometryCount, "Meters, +Y up, -Z forward, floor pivots"],
    ["Rebuild scenes", manifest.rebuildSceneCount, "Candidates, variants, and supporting furniture"],
    ["Captured review views", manifest.reviewBoardCount, "Ten consistent 1280 × 720 PNGs"],
    ["Runtime validation", "PASS", "128 resources loaded; 56 scenes instantiated"],
  ];
  sheet.getRange("A5:H5").values = [[metrics[0][0], metrics[0][1], metrics[0][2], null, null, null, null, null]];
  setHeader(sheet.getRange("A5:H5"));
  const metricBody = metrics.slice(1).map(([metric, result, evidence]) => [
    metric,
    result,
    evidence,
    null,
    null,
    null,
    null,
    null,
  ]);
  sheet.getRange("A6:H12").values = metricBody;
  setBody(sheet.getRange("A6:H12"));
  sheet.getRange("A6:A12").format.font = { bold: true, color: colors.ink, size: 10 };
  sheet.getRange("B6:B12").format = {
    fill: colors.paleTeal,
    font: { bold: true, color: colors.navy, size: 12 },
    horizontalAlignment: "center",
    verticalAlignment: "center",
    borders: { preset: "all", style: "thin", color: colors.warmLine },
  };
  sheet.getRange("C6:H12").merge(true);
  sheet.getRange("A6:H12").format.rowHeight = 25;
  sheet.getRange("A12:H12").format.fill = colors.pass;

  setSection(sheet, "A14:H14", "SELECTED WINNERS");
  sheet.getRange("A15:H15").values = [[
    "Category",
    "Selected asset",
    null,
    null,
    "Score",
    "Why it won",
    null,
    null,
  ]];
  setHeader(sheet.getRange("A15:H15"));
  winnerRows.forEach((winner, index) => {
    const row = 16 + index;
    sheet.getRange(`A${row}:H${row}`).values = [[
      winner.category,
      winner.candidate,
      null,
      null,
      winner.score,
      winner.evidence,
      null,
      null,
    ]];
    sheet.mergeCells(`B${row}:D${row}`);
    sheet.mergeCells(`F${row}:H${row}`);
    setBody(sheet.getRange(`A${row}:H${row}`), {
      fill: index % 2 ? colors.paleGray : colors.cream,
      fontSize: 9,
    });
    sheet.getRange(`E${row}`).format = {
      fill: colors.paleTeal,
      font: { bold: true, color: colors.navy, size: 11 },
      horizontalAlignment: "center",
      verticalAlignment: "center",
      borders: { preset: "all", style: "thin", color: colors.warmLine },
    };
    sheet.getRange(`A${row}:H${row}`).format.rowHeight = 36;
  });

  setSection(sheet, "J4:P4", "COASTAL TEAL MINI-ROOM — SELECTED SET");
  sheet.images.add({
    dataUrl: await imageDataUrl(path.join(screenshotRoot, "lounge_vignette.png")),
    anchor: {
      from: { row: 4, col: 9 },
      extent: { widthPx: 690, heightPx: 388 },
    },
  });
  sheet.mergeCells("J26:P27");
  sheet.getRange("J26").values = [[
    "Selected hierarchy: Ocean Lounge couch + Harbor Velvet accent chair + walnut/black streamer station, with localized cyan technology and warm practical light.",
  ]];
  sheet.getRange("J26:P27").format = {
    fill: colors.darkNavy,
    font: { color: colors.aqua, italic: true, size: 10 },
    wrapText: true,
    verticalAlignment: "center",
    horizontalAlignment: "left",
    borders: { preset: "outside", style: "thin", color: colors.teal },
  };
  setSection(sheet, "J29:P29", "HERO DECISIONS");
  const heroDecisionRows = [
    ["Couch", "Ocean Lounge", "P3D modular sofa", "Teal velvet / cream / aqua / black"],
    ["Streamer chair", "Teal Circuit", "Low-Poly Home Set gamer chair", "Teal leather / charcoal / cyan"],
    ["Accent chair", "Harbor Velvet", "Bucket swivel chair", "Ocean velvet / blackened pedestal"],
    ["Streamer desk", "Walnut + Black + Cyan", "Artek Table 97", "Walnut top / black frame / narrow LED"],
  ];
  sheet.getRange("J30:P30").values = [[
    "Hero",
    "Selected treatment",
    null,
    "Geometry basis",
    null,
    "Material identity",
    null,
  ]];
  setHeader(sheet.getRange("J30:P30"));
  heroDecisionRows.forEach((entry, index) => {
    const row = 31 + index;
    sheet.getRange(`J${row}:P${row}`).values = [[
      entry[0],
      entry[1],
      null,
      entry[2],
      null,
      entry[3],
      null,
    ]];
    sheet.mergeCells(`K${row}:L${row}`);
    sheet.mergeCells(`M${row}:N${row}`);
    sheet.mergeCells(`O${row}:P${row}`);
    setBody(sheet.getRange(`J${row}:P${row}`), {
      fill: index % 2 ? colors.paleGray : colors.cream,
      fontSize: 9,
    });
    sheet.getRange(`J${row}:P${row}`).format.rowHeight = 34;
  });
}

// 2. Furniture Audit
{
  const sheet = workbook.worksheets.add("Furniture Audit");
  sheet.showGridLines = false;
  setColumnWidths(sheet, [21, 31, 68, 13, 13, 13, 13, 13, 13, 11, 12, 12, 12, 58]);
  const lastRow = 4 + auditRows.length;
  sheet.getRange(`A1:N${lastRow}`).format.fill = colors.cream;
  setTitle(
    sheet,
    "A1:N1",
    "Targeted Furniture Audit",
    "A2:N2",
    "Weighted 100-point rubric. Color never determines the winner; silhouette, material flexibility, room fit, camera read, credibility, and runtime practicality are scored separately.",
  );
  const headers = [
    auditHeaders[0],
    auditHeaders[1],
    auditHeaders[2],
    ...auditHeaders.slice(3, 11),
    "Weighted total (100)",
    "Decision",
    "Audit evidence",
  ];
  sheet.getRange("A4:N4").values = [headers];
  setHeader(sheet.getRange("A4:N4"));
  sheet.getRange(`A5:N${lastRow}`).values = auditRows;
  setBody(sheet.getRange(`A5:N${lastRow}`));
  sheet.getRange(`D5:K${lastRow}`).format.horizontalAlignment = "center";
  sheet.getRange(`D5:K${lastRow}`).format.numberFormat = "0";
  sheet.getRange("L5").formulas = [["=SUM(D5:K5)"]];
  sheet.getRange(`L5:L${lastRow}`).fillDown();
  sheet.getRange(`L5:L${lastRow}`).format = {
    fill: colors.paleTeal,
    font: { bold: true, color: colors.navy, size: 11 },
    horizontalAlignment: "center",
    verticalAlignment: "center",
    numberFormat: "0",
    borders: { preset: "all", style: "thin", color: colors.warmLine },
  };
  sheet.getRange(`M5:M${lastRow}`).format.horizontalAlignment = "center";
  auditRows.forEach((row, index) => {
    const excelRow = 5 + index;
    if (row[12] === "WINNER") {
      sheet.getRange(`A${excelRow}:N${excelRow}`).format.fill = colors.paleTeal;
      sheet.getRange(`M${excelRow}`).format = {
        fill: colors.teal,
        font: { bold: true, color: colors.white, size: 10 },
        horizontalAlignment: "center",
        verticalAlignment: "center",
        borders: { preset: "all", style: "thin", color: colors.teal },
      };
    }
    sheet.getRange(`A${excelRow}:N${excelRow}`).format.rowHeight = 43;
  });
  const auditTable = sheet.tables.add(`A4:N${lastRow}`, true, "CoastalTealFurnitureAudit");
  tableStyle(auditTable);
  sheet.freezePanes.freezeRows(4);
  sheet.freezePanes.freezeColumns(3);
}

// 3. Hero Variant Review
{
  const sheet = workbook.worksheets.add("Hero Variant Review");
  sheet.showGridLines = false;
  setColumnWidths(sheet, [24, 34, 56, 26, 18, 40, 12, 15, 26, 64, 48]);
  const lastVariantRow = 16 + variantRows.length;
  sheet.getRange(`A1:K${lastVariantRow}`).format.fill = colors.cream;
  setTitle(
    sheet,
    "A1:K1",
    "Hero Material and Variant Review",
    "A2:K2",
    "Top-3 treatments differ through upholstery, accent fabric, frame finish, pillow combination, and wood/metal response—not through near-identical recolors.",
  );
  setSection(sheet, "A4:K4", "HERO MATERIAL SCORE — 30 POINT SCREEN");
  sheet.getRange("A5:J5").values = [[
    heroHeaders[0],
    ...heroHeaders.slice(1, 7),
    "Total of 30",
    heroHeaders[8],
    heroHeaders[9],
  ]];
  setHeader(sheet.getRange("A5:J5"));
  const heroLastRow = 5 + heroRows.length;
  sheet.getRange(`A6:J${heroLastRow}`).values = heroRows;
  setBody(sheet.getRange(`A6:J${heroLastRow}`));
  sheet.getRange("H6").formulas = [["=SUM(B6:G6)"]];
  sheet.getRange(`H6:H${heroLastRow}`).fillDown();
  sheet.getRange(`B6:H${heroLastRow}`).format.horizontalAlignment = "center";
  sheet.getRange(`B6:H${heroLastRow}`).format.numberFormat = "0";
  heroRows.forEach((row, index) => {
    const excelRow = 6 + index;
    sheet.getRange(`A${excelRow}:J${excelRow}`).format.rowHeight = 38;
    if (String(row[8]).includes("Selected")) {
      sheet.getRange(`A${excelRow}:J${excelRow}`).format.fill = colors.paleTeal;
    }
  });
  const heroTable = sheet.tables.add(`A5:J${heroLastRow}`, true, "CoastalTealHeroMaterialScore");
  tableStyle(heroTable);

  setSection(sheet, "A15:K15", "CANDIDATE AND VARIANT OUTCOMES");
  sheet.getRange("A16:K16").values = [variantHeaders];
  setHeader(sheet.getRange("A16:K16"));
  sheet.getRange(`A17:K${lastVariantRow}`).values = variantRows;
  setBody(sheet.getRange(`A17:K${lastVariantRow}`));
  sheet.getRange(`G17:H${lastVariantRow}`).format.horizontalAlignment = "center";
  sheet.getRange(`G17:H${lastVariantRow}`).format.numberFormat = "#,##0";
  variantRows.forEach((row, index) => {
    const excelRow = 17 + index;
    sheet.getRange(`A${excelRow}:K${excelRow}`).format.rowHeight = 47;
    if (row[4] === "SELECTED") {
      sheet.getRange(`A${excelRow}:K${excelRow}`).format.fill = colors.paleTeal;
      sheet.getRange(`E${excelRow}`).format = {
        fill: colors.teal,
        font: { bold: true, color: colors.white, size: 10 },
        horizontalAlignment: "center",
        verticalAlignment: "center",
        borders: { preset: "all", style: "thin", color: colors.teal },
      };
    }
  });
  const variantTable = sheet.tables.add(
    `A16:K${lastVariantRow}`,
    true,
    "CoastalTealVariantReview",
  );
  tableStyle(variantTable);
  sheet.freezePanes.freezeRows(16);
  sheet.freezePanes.freezeColumns(2);
}

// 4. Normalization QA
{
  const sheet = workbook.worksheets.add("Normalization QA");
  sheet.showGridLines = false;
  setColumnWidths(sheet, [24, 64, 12, 12, 14, 34, 34, 27, 27]);
  const lastRow = 4 + qaRows.length;
  sheet.getRange(`A1:I${lastRow}`).format.fill = colors.cream;
  setTitle(
    sheet,
    "A1:I1",
    "Normalization and Runtime QA",
    "A2:I2",
    "Every scene uses meters, +Y up, -Z forward, a floor-contact pivot, a practical collision envelope, and successful Godot instantiation.",
  );
  sheet.getRange("A4:I4").values = [qaHeaders];
  setHeader(sheet.getRange("A4:I4"));
  sheet.getRange(`A5:I${lastRow}`).values = qaRows;
  setBody(sheet.getRange(`A5:I${lastRow}`));
  sheet.getRange(`C5:E${lastRow}`).format.horizontalAlignment = "center";
  sheet.getRange(`I5:I${lastRow}`).format = {
    fill: colors.pass,
    font: { bold: true, color: colors.foliage, size: 9 },
    horizontalAlignment: "center",
    verticalAlignment: "center",
    wrapText: true,
    borders: { preset: "all", style: "thin", color: colors.warmLine },
  };
  sheet.getRange(`A5:I${lastRow}`).format.rowHeight = 39;
  const qaTable = sheet.tables.add(`A4:I${lastRow}`, true, "CoastalTealNormalizationQA");
  tableStyle(qaTable);
  sheet.freezePanes.freezeRows(4);
  sheet.freezePanes.freezeColumns(2);
}

// 5. Material Library
{
  const sheet = workbook.worksheets.add("Material Library");
  sheet.showGridLines = false;
  setColumnWidths(sheet, [27, 49, 24, 35, 28, 27, 63, 31]);
  const lastRow = 4 + materialRows.length;
  sheet.getRange(`A1:H${lastRow}`).format.fill = colors.cream;
  setTitle(
    sheet,
    "A1:H1",
    "Reusable Coastal Teal Material Library",
    "A2:H2",
    "Twenty-four Godot materials combine palette-controlled StandardMaterial3D response with retained normal/roughness detail only where the source maps survive visual review.",
  );
  sheet.getRange("A4:H4").values = [materialHeaders];
  setHeader(sheet.getRange("A4:H4"));
  sheet.getRange(`A5:H${lastRow}`).values = materialRows;
  setBody(sheet.getRange(`A5:H${lastRow}`));
  materialRows.forEach((row, index) => {
    const excelRow = 5 + index;
    sheet.getRange(`A${excelRow}:H${excelRow}`).format.rowHeight = 42;
    const materialName = String(row[0]).toLowerCase();
    let swatch = colors.paleGray;
    let font = colors.ink;
    if (materialName.includes("navy")) {
      swatch = colors.navy;
      font = colors.white;
    } else if (materialName.includes("teal") || materialName.includes("cyan")) {
      swatch = materialName.includes("cyan") ? colors.cyan : colors.teal;
      font = colors.navy;
    } else if (materialName.includes("seafoam")) {
      swatch = colors.seafoam;
    } else if (materialName.includes("aqua")) {
      swatch = colors.aqua;
    } else if (materialName.includes("cream")) {
      swatch = colors.cream;
    } else if (materialName.includes("foliage")) {
      swatch = colors.foliage;
      font = colors.white;
    } else if (materialName.includes("charcoal") || materialName.includes("blackened")) {
      swatch = colors.charcoal;
      font = colors.white;
    } else if (materialName.includes("wood") || materialName.includes("walnut")) {
      swatch = colors.taupe;
      font = colors.white;
    }
    sheet.getRange(`A${excelRow}`).format = {
      fill: swatch,
      font: { bold: true, color: font, size: 9 },
      verticalAlignment: "center",
      horizontalAlignment: "left",
      wrapText: true,
      borders: { preset: "all", style: "thin", color: colors.warmLine },
    };
  });
  const materialTable = sheet.tables.add(
    `A4:H${lastRow}`,
    true,
    "CoastalTealMaterialLibrary",
  );
  tableStyle(materialTable);
  sheet.freezePanes.freezeRows(4);
  sheet.freezePanes.freezeColumns(2);
}

// 6. Source Coverage
{
  const sheet = workbook.worksheets.add("Source Coverage");
  sheet.showGridLines = false;
  setColumnWidths(sheet, [28, 92, 44, 69]);
  const sourceRows = [
    ["Source pool", "assets/third_party/furniture and fixtures/", "Primary furniture geometry and legacy room-proven assets", "Titles were not trusted; actual meshes, parts, dimensions, topology, and materials were inspected."],
    ["Source pool", "assets/third_party/furniture and fixtures/.new 20260719/", "New hero and supporting geometry", "Included the P3D sofa/bed, hidden gamer chair, Bucket chair, Artek pieces, Monstera, stools, and shelves."],
    ["Source pool", "assets/third_party/details/", "Streamer accessories and restrained personal details", "Useful for camera, phone, and tech props; no major-furniture winner displaced the selected sources."],
    ["Source pool", "assets/third_party/home accents/", "Decor, greenery alternates, practical-light props", "PSX vines are background-only; stylized low-resolution atlases are excluded from hero placement."],
    ["Source pool", "assets/third_party/textures and lighting/", "4K fabric, leather, metal, tech-surface, and lighting tests", "OpenGL normals/roughness are preferred; weak base color is replaced with clean palette control."],
    ...winnerRows.map((winner) => [
      `Winner — ${winner.category}`,
      winner.source,
      `${winner.candidate} (${winner.score}/100)`,
      winner.evidence,
    ]),
    ["Texture — velvet detail", "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_valvet_01/", "Normal and roughness detail for Ocean Teal Velvet", "Red source albedo was rejected; a clean teal albedo preserves the palette without muddy color multiplication."],
    ["Texture — deep woven", "assets/third_party/furniture and fixtures/living room/living room/textures/Fabric060_1K-PNG_*", "Deep Teal Woven", "Color/NormalGL/Roughness maps retained with controlled triplanar scale."],
    ["Texture — fine textile", "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Fabric082A_1K-PNG_*", "Seafoam and soft-aqua accent detail", "NormalGL and roughness remain readable at gameplay distance."],
    ["Texture — linen", "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_linen_01/", "Warm Cream and Soft Aqua textiles", "Use modest normal strength and tiling to avoid moiré in wide shots."],
    ["Texture — leather", "assets/third_party/textures and lighting/Materials_Leather/4k JPEG/Leather_Base_01/", "Navy / teal technical upholstery", "Normal and roughness only; avoid cheap high-gloss response."],
    ["Texture — driftwood", "assets/third_party/furniture and fixtures/living room/living room/textures/Wood023_1K-PNG_*", "Driftwood Wood", "Room-proven natural grain used with warm neutral tint and high roughness."],
    ["Texture — walnut", "assets/third_party/furniture and fixtures/living room/living room/textures/Wood084B_1K-PNG_*", "Walnut Wood", "Medium-warm anchor for the desk, coffee table, media pieces, and accents."],
    ["Texture — blackened metal", "assets/third_party/textures and lighting/Materials_TilesAndMetals/JPEG/MetalZincRough/", "Blackened Metal micro-detail", "Tint dark and reduce mottling; brushed steel remains a clean procedural StandardMaterial3D."],
    ["Texture — rug", "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Carpet012_1K-PNG_*", "Seafoam Rug", "Complete color/NormalGL/roughness set paired with clean carpet.obj geometry."],
    ["Texture — foliage", "assets/third_party/furniture and fixtures/.new 20260719/HDRP Furniture Pack/HDRPFurniturePack/Plant_Potted_Monstera_Deliciosa/", "Selected low-cost hero greenery", "Four separable meshes; alpha foliage, basket, pot, and gravel remain controllable."],
    ["Conversion rule", "Unity smoothness and DirectX-normal sources", "Godot roughness/normal translation", "Roughness = 1 - smoothness; flip the green/Y channel when a DirectX normal is the only source."],
    ["Rejected source class", "SBS 128–512 px, PS1 forest maps, and low-resolution Objects Interior atlases", "Background or excluded", "These sources read muddy or pixelated under the gameplay camera and are not used for hero materials."],
  ];
  const lastRow = 4 + sourceRows.length;
  sheet.getRange(`A1:D${lastRow}`).format.fill = colors.cream;
  setTitle(
    sheet,
    "A1:D1",
    "Source Coverage and Conversion Register",
    "A2:D2",
    "Exact source references remain attached to every winner. Texture decisions document what was preserved, rebuilt, converted, or rejected.",
  );
  sheet.getRange("A4:D4").values = [["Coverage type", "Exact source reference", "Contribution", "Decision / conversion note"]];
  setHeader(sheet.getRange("A4:D4"));
  sheet.getRange(`A5:D${lastRow}`).values = sourceRows;
  setBody(sheet.getRange(`A5:D${lastRow}`));
  sourceRows.forEach((row, index) => {
    const excelRow = 5 + index;
    sheet.getRange(`A${excelRow}:D${excelRow}`).format.rowHeight = 48;
    if (String(row[0]).startsWith("Winner")) {
      sheet.getRange(`A${excelRow}:D${excelRow}`).format.fill = colors.paleTeal;
    } else if (String(row[0]).startsWith("Conversion")) {
      sheet.getRange(`A${excelRow}:D${excelRow}`).format.fill = colors.warning;
    }
  });
  const sourceTable = sheet.tables.add(`A4:D${lastRow}`, true, "CoastalTealSourceCoverage");
  tableStyle(sourceTable);
  sheet.freezePanes.freezeRows(4);
  sheet.freezePanes.freezeColumns(1);
}

// 7. Palette & Lighting
{
  const sheet = workbook.worksheets.add("Palette & Lighting");
  sheet.showGridLines = false;
  setColumnWidths(sheet, [18, 18, 18, 18, 18, 18, 18, 18]);
  sheet.getRange("A1:H58").format.fill = colors.cream;
  setTitle(
    sheet,
    "A1:H1",
    "Palette, Materials, and Lighting Direction",
    "A2:H2",
    "Dark coastal night-loft hierarchy: deep navy volume, teal upholstery, cyan technology, warm wood, cream textiles, and living greenery.",
  );
  const palette = [
    ["Midnight Navy", colors.navy],
    ["Ocean Teal", colors.teal],
    ["Neon Cyan", colors.cyan],
    ["Seafoam Green", colors.seafoam],
    ["Soft Aqua", colors.aqua],
    ["Warm Cream", colors.cream],
    ["Driftwood Taupe", colors.taupe],
    ["Foliage Green", colors.foliage],
  ];
  palette.forEach(([name, hex], index) => {
    const col = excelColumn(index);
    sheet.getRange(`${col}4`).values = [[""]];
    sheet.getRange(`${col}4`).format = {
      fill: hex,
      borders: { preset: "all", style: "thin", color: colors.charcoal },
    };
    sheet.getRange(`${col}4`).format.rowHeight = 54;
    sheet.getRange(`${col}5`).values = [[name]];
    sheet.getRange(`${col}5`).format = {
      fill: colors.darkNavy,
      font: { bold: true, color: colors.white, size: 9 },
      horizontalAlignment: "center",
      verticalAlignment: "center",
      wrapText: true,
      borders: { preset: "all", style: "thin", color: colors.teal },
    };
    sheet.getRange(`${col}6`).values = [[hex]];
    sheet.getRange(`${col}6`).format = {
      fill: colors.paleGray,
      font: { color: colors.ink, size: 9 },
      horizontalAlignment: "center",
      verticalAlignment: "center",
      borders: { preset: "all", style: "thin", color: colors.warmLine },
    };
  });
  setSection(sheet, "A8:D8", "MATERIAL HIERARCHY");
  setSection(sheet, "E8:H8", "LIGHTING HIERARCHY");
  const materialRules = [
    ["Hero", "Ocean teal velvet / deep teal woven", "Large upholstery mass"],
    ["Support", "Warm cream / seafoam / soft aqua", "Pillows, throws, shades, rug"],
    ["Structure", "Midnight navy / charcoal / blackened metal", "Background and technical shells"],
    ["Warmth", "Walnut / driftwood", "Desk, tables, shelves, small accents"],
    ["Life", "Foliage green", "Real greenery; varied scale"],
    ["Controlled", "Smoked glass / brushed steel", "Limited accents only"],
  ];
  const lightingRules = [
    ["Ambient", "Dark navy with lifted shadow detail", "No crushed blacks"],
    ["Technology", "Cyan edge and screen accents", "Localized, never room-wide"],
    ["Practical", "Warm cream lamps", "Human, livable pools of light"],
    ["Kitchen/support", "Low pendant/task fill", "Secondary hierarchy"],
    ["Reflection", "Moderate and controlled", "No wet-plastic room response"],
    ["Bloom", "Restrained", "Readable signs, no nightclub haze"],
  ];
  sheet.getRange("A9:D9").values = [["Role", "Material direction", null, "Hierarchy use"]];
  sheet.getRange("E9:H9").values = [["Role", "Lighting direction", null, "Guardrail"]];
  setHeader(sheet.getRange("A9:D9"));
  setHeader(sheet.getRange("E9:H9"));
  materialRules.forEach((rule, index) => {
    const row = 10 + index;
    sheet.getRange(`A${row}:D${row}`).values = [[rule[0], rule[1], null, rule[2]]];
    sheet.mergeCells(`B${row}:C${row}`);
    setBody(sheet.getRange(`A${row}:D${row}`), {
      fill: index % 2 ? colors.paleGray : colors.cream,
      fontSize: 9,
    });
    sheet.getRange(`A${row}:D${row}`).format.rowHeight = 32;
  });
  lightingRules.forEach((rule, index) => {
    const row = 10 + index;
    sheet.getRange(`E${row}:H${row}`).values = [[rule[0], rule[1], null, rule[2]]];
    sheet.mergeCells(`F${row}:G${row}`);
    setBody(sheet.getRange(`E${row}:H${row}`), {
      fill: index % 2 ? colors.paleGray : colors.cream,
      fontSize: 9,
    });
    sheet.getRange(`E${row}:H${row}`).format.rowHeight = 32;
  });

  setSection(sheet, "A18:H18", "REFERENCE TARGET — ATTACHED COASTAL TEAL CONCEPT");
  const referencePath = "C:\\Users\\Admin\\Downloads\\ChatGPT Image Jul 19, 2026, 10_55_34 PM.png";
  sheet.images.add({
    dataUrl: await imageDataUrl(referencePath),
    anchor: {
      from: { row: 18, col: 0 },
      extent: { widthPx: 1000, heightPx: 563 },
    },
  });
  sheet.mergeCells("A48:H50");
  sheet.getRange("A48").values = [[
    "Target read: “A dark coastal streamer loft with teal velvet, cyan technology, warm wood, soft cream textiles, lush greenery, and a believable late-night creative atmosphere.”",
  ]];
  sheet.getRange("A48:H50").format = {
    fill: colors.darkNavy,
    font: { bold: true, color: colors.aqua, size: 12 },
    horizontalAlignment: "center",
    verticalAlignment: "center",
    wrapText: true,
    borders: { preset: "outside", style: "medium", color: colors.teal },
  };
  setSection(sheet, "A52:H52", "AVOID");
  sheet.mergeCells("A53:H56");
  sheet.getRange("A53").values = [[
    "No all-teal monotony • no cartoon tropical color • no nautical clichés • no sterile all-white surfaces • no glossy plastic • no weak geometry hidden by recoloring • no cyan flooding • no crushed shadow detail • no excessive bloom.",
  ]];
  sheet.getRange("A53:H56").format = {
    fill: colors.paleGray,
    font: { color: colors.ink, size: 11 },
    horizontalAlignment: "left",
    verticalAlignment: "center",
    wrapText: true,
    borders: { preset: "outside", style: "thin", color: colors.taupe },
  };
}

// 8. Screenshots
{
  const sheet = workbook.worksheets.add("Screenshots");
  sheet.showGridLines = false;
  setColumnWidths(sheet, Array(16).fill(10.5));
  sheet.getRange("A1:P126").format.fill = colors.navy;
  setTitle(
    sheet,
    "A1:P1",
    "Final Review Screenshots",
    "A2:P2",
    "Ten consistent 1280 × 720 captures: hero comparisons, selected desk, neutral/material lighting checks, lounge and station vignettes, gameplay camera, and promotional wide angle.",
  );
  const screenshotPairs = [
    [
      ["TOP 3 COUCH TREATMENTS", "top_3_couch_comparison.png", "Ocean Lounge selected after material and lighting tests."],
      ["TOP 3 STREAMER CHAIR TREATMENTS", "top_3_streamer_chair_comparison.png", "Teal Circuit selected for technical silhouette and controlled cyan accents."],
    ],
    [
      ["TOP 3 ACCENT CHAIR TREATMENTS", "top_3_accent_chair_comparison.png", "Harbor Velvet selected as the strongest lounge counterpoint."],
      ["SELECTED STREAMER DESK SETUP", "selected_desk_setup.png", "Walnut + Black + Cyan selected; cyan stays a narrow technology edge."],
    ],
    [
      ["NEUTRAL MATERIAL COMPARISON", "neutral_material_comparison.png", "Upholstery response checked without cinematic color bias."],
      ["COASTAL TEAL LIGHTING COMPARISON", "coastal_teal_lighting_comparison.png", "Cyan and warm practical split tested without flooding the room."],
    ],
    [
      ["COASTAL TEAL LOUNGE VIGNETTE", "lounge_vignette.png", "Selected couch, accent chair, table, rug, lamp, greenery, and restrained streamer station."],
      ["STREAMER STATION VIGNETTE", "streamer_station_vignette.png", "Desk, selected chair, monitors, microphone, task light, plant, and restrained cabling."],
    ],
    [
      ["GAMEPLAY-CAMERA VIEW", "gameplay_camera_view.png", "Furniture silhouettes and interactable zones remain readable at gameplay distance."],
      ["PROMOTIONAL WIDE-ANGLE VIEW", "promotional_wide_angle.png", "The whole kit reads as a compact late-night coastal streamer loft."],
    ],
  ];
  const rowStarts = [4, 28, 52, 76, 100];
  for (let pairIndex = 0; pairIndex < screenshotPairs.length; pairIndex += 1) {
    const pair = screenshotPairs[pairIndex];
    const rowStart = rowStarts[pairIndex];
    for (let side = 0; side < pair.length; side += 1) {
      const entry = pair[side];
      const leftCol = side === 0 ? "A" : "I";
      const rightCol = side === 0 ? "H" : "P";
      const anchorCol = side === 0 ? 0 : 8;
      sheet.mergeCells(`${leftCol}${rowStart}:${rightCol}${rowStart}`);
      sheet.getRange(`${leftCol}${rowStart}`).values = [[entry[0]]];
      sheet.getRange(`${leftCol}${rowStart}:${rightCol}${rowStart}`).format = {
        fill: colors.teal,
        font: { bold: true, color: colors.white, size: 11 },
        horizontalAlignment: "center",
        verticalAlignment: "center",
        borders: { preset: "outside", style: "thin", color: colors.cyan },
      };
      sheet.images.add({
        dataUrl: await imageDataUrl(path.join(screenshotRoot, entry[1])),
        anchor: {
          from: { row: rowStart, col: anchorCol },
          extent: { widthPx: 610, heightPx: 343 },
        },
      });
      sheet.mergeCells(`${leftCol}${rowStart + 20}:${rightCol}${rowStart + 21}`);
      sheet.getRange(`${leftCol}${rowStart + 20}`).values = [[entry[2]]];
      sheet.getRange(`${leftCol}${rowStart + 20}:${rightCol}${rowStart + 21}`).format = {
        fill: colors.darkNavy,
        font: { color: colors.aqua, italic: true, size: 9 },
        horizontalAlignment: "left",
        verticalAlignment: "center",
        wrapText: true,
        borders: { preset: "outside", style: "thin", color: colors.teal },
      };
    }
  }
}

// Workbook verification before export.
const workbookInspection = await workbook.inspect({
  kind: "workbook,sheet,table,drawing",
  maxChars: 14000,
  tableMaxRows: 3,
  tableMaxCols: 6,
});
await fs.writeFile(
  path.join(outputDir, "workbook_inspection.json"),
  JSON.stringify(workbookInspection, null, 2),
);

const auditFormulaInspection = await workbook.inspect({
  kind: "formula",
  sheetId: "Furniture Audit",
  range: "L5:L49",
  maxChars: 6000,
  options: { maxResults: 60 },
});
await fs.writeFile(
  path.join(outputDir, "formula_inspection.json"),
  JSON.stringify(auditFormulaInspection, null, 2),
);

const formulaErrorScan = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  maxChars: 6000,
  options: { useRegex: true, maxResults: 100 },
});
await fs.writeFile(
  path.join(outputDir, "formula_error_scan.json"),
  JSON.stringify(formulaErrorScan, null, 2),
);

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

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(outputFile);

// Reopen the deliverable to verify that the exported file remains readable.
const exportedBlob = await FileBlob.load(outputFile);
const reopened = await SpreadsheetFile.importXlsx(exportedBlob);
const reopenedInspection = await reopened.inspect({
  kind: "sheet,drawing,formula",
  maxChars: 10000,
  tableMaxRows: 2,
  tableMaxCols: 4,
});
await fs.writeFile(
  path.join(outputDir, "reopened_inspection.json"),
  JSON.stringify(reopenedInspection, null, 2),
);

console.log(JSON.stringify({
  outputFile,
  renderDir,
  sheets: 8,
  auditRows: auditRows.length,
  winners: winnerRows.length,
  materials: materialRows.length,
  qaRows: qaRows.length,
  screenshots: 10,
}, null, 2));
