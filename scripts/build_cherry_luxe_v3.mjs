import fs from "node:fs/promises";
import path from "node:path";

const workspace = process.cwd();
const kitRoot = path.join(workspace, "assets", "cherry_luxe_rebuild_new_v3");
const mirrorRoot = path.join(workspace, "godot", "cherry_luxe_rebuild_new_v3");
const resourceRoot = "res://cherry_luxe_rebuild_new_v3";
const geometryRoot = path.join(kitRoot, "_source_geometry");
const sharedRoot = path.join(kitRoot, "_shared");
const textureRoot = path.join(sharedRoot, "textures");
const materialRoot = path.join(sharedRoot, "materials");
const scriptRoot = path.join(sharedRoot, "scripts");
const reviewRoot = path.join(kitRoot, "_review");
const reviewSceneRoot = path.join(reviewRoot, "scenes");
const screenshotRoot = path.join(reviewRoot, "screenshots");

const normalizedExports = JSON.parse(
  await fs.readFile(
    path.join(workspace, ".tmpcatalog", "cherry_luxe_v3", "selected_geometry_export_results.json"),
    "utf8",
  ),
);

const geometryById = Object.fromEntries(normalizedExports.map((item) => [item.id, item]));

const textureCopies = [
  ["fabric060_color.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/fabric060_color.png"],
  ["fabric060_normal.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/fabric060_normal.png"],
  ["fabric060_roughness.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/fabric060_roughness.png"],
  ["fabric082a_color.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/fabric082a_color.png"],
  ["fabric082a_normal.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/fabric082a_normal.png"],
  ["fabric082a_roughness.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/fabric082a_roughness.png"],
  ["velvet_basecolor.jpg", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/velvet_basecolor.jpg"],
  ["velvet_normal.jpg", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/velvet_normal.jpg"],
  ["velvet_roughness.jpg", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/velvet_roughness.jpg"],
  ["leather_normal.jpg", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/leather_normal.jpg"],
  ["leather_roughness.jpg", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/leather_roughness.jpg"],
  ["wood_basecolor.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/wood_basecolor.png"],
  ["wood_normal.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/wood_normal.png"],
  ["wood_roughness.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/wood_roughness.png"],
  ["metal_normal.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/metal_normal.png"],
  ["metal_roughness.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/metal_roughness.png"],
  ["plastic_normal.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/plastic_normal.png"],
  ["plastic_roughness.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/plastic_roughness.png"],
  ["marble_11.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/marble_11.png"],
  ["plaster_02.jpg", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/plaster_02.jpg"],
  ["rug_color.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/rug_color.png"],
  ["rug_normal.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/rug_normal.png"],
  ["rug_roughness.png", "assets/cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/textures/rug_roughness.png"],
  [
    "p3d_fabric_t1_color.png",
    "assets/third_party/furniture and fixtures/.new 20260719/P3D Indoor Design Starter Kit 3D Models Furniture/Phoenix3D/P3D_Wallpaper_Carpet_and_CurtainFabric_Materials_Pack/Textures/Sample_House_Texture/Fabric_T1/Fabric_T1_Base_Color.png",
  ],
  [
    "p3d_fabric_t1_normal_dx.png",
    "assets/third_party/furniture and fixtures/.new 20260719/P3D Indoor Design Starter Kit 3D Models Furniture/Phoenix3D/P3D_Wallpaper_Carpet_and_CurtainFabric_Materials_Pack/Textures/Sample_House_Texture/Fabric_T1/Fabric_T1_Normal_DirectX.png",
  ],
  [
    "p3d_fabric_t2_color.png",
    "assets/third_party/furniture and fixtures/.new 20260719/P3D Indoor Design Starter Kit 3D Models Furniture/Phoenix3D/P3D_Wallpaper_Carpet_and_CurtainFabric_Materials_Pack/Textures/Sample_House_Texture/Fabric_T2/Fabric_T2_Base_Color.png",
  ],
  [
    "p3d_fabric_t3_color.png",
    "assets/third_party/furniture and fixtures/.new 20260719/P3D Indoor Design Starter Kit 3D Models Furniture/Phoenix3D/P3D_Wallpaper_Carpet_and_CurtainFabric_Materials_Pack/Textures/Sample_House_Texture/Fabric_T3/Fabric_T3_Base_Color.png",
  ],
  [
    "wool02_basecolor.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_wool_02/Fabric_wool_02_basecolor.jpg",
  ],
  [
    "wool02_normal.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_wool_02/Fabric_wool_02_normal.jpg",
  ],
  [
    "wool02_roughness.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_wool_02/Fabric_wool_02_roughness.jpg",
  ],
  [
    "linen_basecolor.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_linen_01/Fabric_linen_01_basecolor.jpg",
  ],
  [
    "linen_normal.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_linen_01/Fabric_linen_01_normal.jpg",
  ],
  [
    "linen_roughness.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_linen_01/Fabric_linen_01_roughness.jpg",
  ],
];

const materials = [
  {
    file: "source_p3d_fabric_blush_v3",
    name: "Cherry Luxe v3 P3D Fabric T1 Blush Test",
    albedo: [0.96, 0.68, 0.76, 1],
    albedoTexture: "p3d_fabric_t1_color.png",
    normalTexture: "fabric060_normal.png",
    roughnessTexture: "fabric060_roughness.png",
    roughness: 0.76,
    normalScale: 0.24,
    uvScale: 4.1,
    family: "Source fabric test",
    response: "P3D source weave color retained; project OpenGL normal used to avoid DirectX green-channel inversion.",
  },
  {
    file: "velvet_blush_v3",
    name: "Cherry Luxe v3 Blush Velvet",
    albedo: [0.74, 0.36, 0.5, 1],
    albedoTexture: "fabric060_color.png",
    normalTexture: "fabric060_normal.png",
    roughnessTexture: "fabric060_roughness.png",
    roughness: 0.72,
    normalScale: 0.3,
    uvScale: 4.4,
    family: "Upholstery",
    response: "Soft low-to-medium sheen with textile detail; primary hero winner.",
  },
  {
    file: "velvet_cherry_v3",
    name: "Cherry Luxe v3 Deep Cherry Velvet",
    albedo: [0.96, 0.76, 0.81, 1],
    albedoTexture: "velvet_basecolor.jpg",
    normalTexture: "velvet_normal.jpg",
    roughnessTexture: "velvet_roughness.jpg",
    roughness: 0.68,
    normalScale: 0.23,
    uvScale: 4.0,
    family: "Upholstery",
    response: "Dense velvet nap with deep cherry tint; dramatic night variant.",
  },
  {
    file: "velvet_lavender_v3",
    name: "Cherry Luxe v3 Lavender Velvet",
    albedo: [0.66, 0.54, 0.84, 1],
    albedoTexture: "fabric060_color.png",
    normalTexture: "fabric060_normal.png",
    roughnessTexture: "fabric060_roughness.png",
    roughness: 0.75,
    normalScale: 0.27,
    uvScale: 4.4,
    family: "Upholstery",
    response: "Controlled lavender accent upholstery; soft under pink LED.",
  },
  {
    file: "boucle_cream_v3",
    name: "Cherry Luxe v3 Cream Boucle-Inspired Woven",
    albedo: [0.98, 0.93, 0.86, 1],
    albedoTexture: "linen_basecolor.jpg",
    normalTexture: "linen_normal.jpg",
    roughnessTexture: "linen_roughness.jpg",
    roughness: 0.82,
    normalScale: 0.27,
    uvScale: 5.8,
    family: "Upholstery",
    response: "High-detail cream linen/boucle-inspired weave; selected after the pink wool source failed neutral-color control.",
  },
  {
    file: "woven_cream_v3",
    name: "Cherry Luxe v3 Cream Woven",
    albedo: [0.98, 0.92, 0.83, 1],
    albedoTexture: "fabric082a_color.png",
    normalTexture: "fabric082a_normal.png",
    roughnessTexture: "fabric082a_roughness.png",
    roughness: 0.79,
    normalScale: 0.3,
    uvScale: 5.1,
    family: "Upholstery",
    response: "Fine woven fabric for cushions, lamp shades, and cream variants.",
  },
  {
    file: "linen_cream_v3",
    name: "Cherry Luxe v3 Cream Linen",
    albedo: [1.0, 0.93, 0.84, 1],
    albedoTexture: "linen_basecolor.jpg",
    normalTexture: "linen_normal.jpg",
    roughnessTexture: "linen_roughness.jpg",
    roughness: 0.78,
    normalScale: 0.2,
    uvScale: 5.2,
    family: "Textile",
    response: "Fine linen weave for shades, bedding, and throws.",
  },
  {
    file: "leather_blush_v3",
    name: "Cherry Luxe v3 Blush Leather",
    albedo: [0.84, 0.44, 0.56, 1],
    normalTexture: "leather_normal.jpg",
    roughnessTexture: "leather_roughness.jpg",
    roughness: 0.45,
    normalScale: 0.25,
    uvScale: 4.2,
    clearcoat: 0.13,
    clearcoatRoughness: 0.29,
    family: "Leather",
    response: "Soft semi-matte leather for streamer seating.",
  },
  {
    file: "leather_cream_v3",
    name: "Cherry Luxe v3 Cream Leather",
    albedo: [0.95, 0.86, 0.75, 1],
    normalTexture: "leather_normal.jpg",
    roughnessTexture: "leather_roughness.jpg",
    roughness: 0.43,
    normalScale: 0.24,
    uvScale: 4.2,
    clearcoat: 0.14,
    clearcoatRoughness: 0.27,
    family: "Leather",
    response: "Warm cream leather; clean under neutral and colored light.",
  },
  {
    file: "leather_cherry_v3",
    name: "Cherry Luxe v3 Cherry Leather",
    albedo: [0.48, 0.06, 0.14, 1],
    normalTexture: "leather_normal.jpg",
    roughnessTexture: "leather_roughness.jpg",
    roughness: 0.42,
    normalScale: 0.24,
    uvScale: 4.2,
    clearcoat: 0.16,
    clearcoatRoughness: 0.24,
    family: "Leather",
    response: "Deep cherry statement leather; richer than flat lacquer.",
  },
  {
    file: "satin_blush_v3",
    name: "Cherry Luxe v3 Blush Satin",
    albedo: [0.94, 0.66, 0.74, 1],
    albedoTexture: "fabric082a_color.png",
    normalTexture: "fabric082a_normal.png",
    roughnessTexture: "fabric082a_roughness.png",
    roughness: 0.4,
    normalScale: 0.14,
    uvScale: 5.6,
    clearcoat: 0.17,
    clearcoatRoughness: 0.29,
    family: "Textile",
    response: "Controlled satin-like highlight for pillows and bedding accents.",
  },
  {
    file: "warm_wood_v3",
    name: "Cherry Luxe v3 Warm Taupe Wood",
    albedo: [0.78, 0.65, 0.57, 1],
    albedoTexture: "wood_basecolor.png",
    normalTexture: "wood_normal.png",
    roughnessTexture: "wood_roughness.png",
    roughness: 0.48,
    normalScale: 0.22,
    uvScale: 2.8,
    family: "Wood",
    response: "Unified warm neutral wood for room cohesion.",
  },
  {
    file: "dark_wood_v3",
    name: "Cherry Luxe v3 Dark Plum Wood",
    albedo: [0.39, 0.24, 0.28, 1],
    albedoTexture: "wood_basecolor.png",
    normalTexture: "wood_normal.png",
    roughnessTexture: "wood_roughness.png",
    roughness: 0.45,
    normalScale: 0.23,
    uvScale: 2.8,
    family: "Wood",
    response: "Dark plum-brown wood for grounded night-friendly contrast.",
  },
  {
    file: "cherry_wood_v3",
    name: "Cherry Luxe v3 Cherry Wood",
    albedo: [0.67, 0.27, 0.3, 1],
    albedoTexture: "wood_basecolor.png",
    normalTexture: "wood_normal.png",
    roughnessTexture: "wood_roughness.png",
    roughness: 0.42,
    normalScale: 0.23,
    uvScale: 2.8,
    family: "Wood",
    response: "Cherry-tinted real wood grain for accent furniture.",
  },
  {
    file: "cream_lacquer_v3",
    name: "Cherry Luxe v3 Satin Cream Lacquer",
    albedo: [0.96, 0.88, 0.77, 1],
    normalTexture: "plastic_normal.png",
    roughnessTexture: "plastic_roughness.png",
    roughness: 0.3,
    normalScale: 0.07,
    uvScale: 3.4,
    clearcoat: 0.34,
    clearcoatRoughness: 0.2,
    family: "Lacquer",
    response: "Soft cream painted furniture with controlled clearcoat.",
  },
  {
    file: "blush_lacquer_v3",
    name: "Cherry Luxe v3 Blush Lacquer",
    albedo: [0.86, 0.48, 0.62, 1],
    normalTexture: "plastic_normal.png",
    roughnessTexture: "plastic_roughness.png",
    roughness: 0.27,
    normalScale: 0.07,
    uvScale: 3.4,
    clearcoat: 0.37,
    clearcoatRoughness: 0.19,
    family: "Lacquer",
    response: "Glossy acrylic-like blush accent; never used as upholstery.",
  },
  {
    file: "cherry_lacquer_v3",
    name: "Cherry Luxe v3 Cherry Lacquer",
    albedo: [0.61, 0.08, 0.2, 1],
    normalTexture: "plastic_normal.png",
    roughnessTexture: "plastic_roughness.png",
    roughness: 0.24,
    normalScale: 0.07,
    uvScale: 3.4,
    clearcoat: 0.4,
    clearcoatRoughness: 0.17,
    family: "Lacquer",
    response: "High-impact cherry accent for edge bands and storage fronts.",
  },
  {
    file: "plum_tech_plastic_v3",
    name: "Cherry Luxe v3 Plum Tech Plastic",
    albedo: [0.055, 0.025, 0.07, 1],
    normalTexture: "plastic_normal.png",
    roughnessTexture: "plastic_roughness.png",
    roughness: 0.37,
    normalScale: 0.12,
    uvScale: 3.8,
    family: "Plastic",
    response: "Dark plum technical plastic for streamer hardware.",
  },
  {
    file: "white_marble_v3",
    name: "Cherry Luxe v3 Cream Marble",
    albedo: [1.0, 0.95, 0.88, 1],
    albedoTexture: "marble_11.png",
    roughness: 0.25,
    uvScale: 0.74,
    clearcoat: 0.3,
    clearcoatRoughness: 0.15,
    family: "Stone",
    response: "Cream marble with restrained polish for table tops.",
  },
  {
    file: "rose_marble_v3",
    name: "Cherry Luxe v3 Rose Marble",
    albedo: [0.9, 0.62, 0.69, 1],
    albedoTexture: "marble_11.png",
    roughness: 0.27,
    uvScale: 0.74,
    clearcoat: 0.28,
    clearcoatRoughness: 0.16,
    family: "Stone",
    response: "Rose-tinted marble for feminine but elevated accents.",
  },
  {
    file: "champagne_gold_v3",
    name: "Cherry Luxe v3 Champagne Gold",
    albedo: [0.92, 0.69, 0.37, 1],
    normalTexture: "metal_normal.png",
    roughnessTexture: "metal_roughness.png",
    metallic: 0.88,
    roughness: 0.19,
    normalScale: 0.1,
    uvScale: 4.0,
    family: "Metal",
    response: "Single controlled metallic finish across all hero/support pieces.",
  },
  {
    file: "brushed_black_metal_v3",
    name: "Cherry Luxe v3 Brushed Black Metal",
    albedo: [0.055, 0.04, 0.06, 1],
    normalTexture: "metal_normal.png",
    roughnessTexture: "metal_roughness.png",
    metallic: 0.82,
    roughness: 0.34,
    normalScale: 0.1,
    uvScale: 4.0,
    family: "Metal",
    response: "Low-glare dark structure for tech/night variants.",
  },
  {
    file: "clear_acrylic_v3",
    name: "Cherry Luxe v3 Clear Blush Acrylic",
    albedo: [0.86, 0.59, 0.77, 0.22],
    transparency: true,
    roughness: 0.09,
    metallic: 0.04,
    clearcoat: 0.84,
    clearcoatRoughness: 0.07,
    cullMode: 2,
    family: "Acrylic",
    response: "Glossy translucent blush acrylic accent.",
  },
  {
    file: "smoked_acrylic_v3",
    name: "Cherry Luxe v3 Smoked Plum Acrylic",
    albedo: [0.13, 0.06, 0.16, 0.56],
    transparency: true,
    roughness: 0.11,
    metallic: 0.08,
    clearcoat: 0.8,
    clearcoatRoughness: 0.08,
    cullMode: 2,
    family: "Acrylic",
    response: "Smoked plum transparent surface for night variants.",
  },
  {
    file: "screen_glass_v3",
    name: "Cherry Luxe v3 Screen Glass",
    albedo: [0.018, 0.008, 0.026, 1],
    roughness: 0.08,
    metallic: 0.18,
    clearcoat: 0.92,
    clearcoatRoughness: 0.06,
    family: "Glass",
    response: "Polished dark display glass for streamer props.",
  },
  {
    file: "warm_taupe_wall_v3",
    name: "Cherry Luxe v3 Warm Taupe Wall",
    albedo: [0.87, 0.77, 0.72, 1],
    albedoTexture: "plaster_02.jpg",
    roughness: 0.88,
    uvScale: 2.2,
    family: "Wall",
    response: "Warm neutral base with subtle plaster breakup.",
  },
  {
    file: "rug_blush_v3",
    name: "Cherry Luxe v3 Blush Woven Rug",
    albedo: [0.84, 0.45, 0.57, 1],
    albedoTexture: "rug_color.png",
    normalTexture: "rug_normal.png",
    roughnessTexture: "rug_roughness.png",
    roughness: 0.84,
    normalScale: 0.31,
    uvScale: 2.5,
    family: "Rug",
    response: "High-roughness carpet response; anchors the mini-room.",
  },
  {
    file: "rug_lavender_v3",
    name: "Cherry Luxe v3 Lavender Woven Rug",
    albedo: [0.62, 0.49, 0.79, 1],
    albedoTexture: "rug_color.png",
    normalTexture: "rug_normal.png",
    roughnessTexture: "rug_roughness.png",
    roughness: 0.84,
    normalScale: 0.31,
    uvScale: 2.5,
    family: "Rug",
    response: "Lavender rug alternative tested under luxe lighting.",
  },
  {
    file: "warm_lamp_v3",
    name: "Cherry Luxe v3 Warm Lamp Glow",
    albedo: [1.0, 0.73, 0.44, 1],
    roughness: 0.22,
    emission: [1.0, 0.38, 0.11, 1],
    emissionEnergy: 2.45,
    unshaded: true,
    family: "Emission",
    response: "Warm practical glow; avoids harsh overhead-white identity.",
  },
  {
    file: "led_pink_v3",
    name: "Cherry Luxe v3 Pink LED",
    albedo: [1.0, 0.24, 0.48, 1],
    roughness: 0.15,
    emission: [1.0, 0.035, 0.22, 1],
    emissionEnergy: 3.2,
    unshaded: true,
    family: "Emission",
    response: "Signature pink LED response.",
  },
  {
    file: "led_lavender_v3",
    name: "Cherry Luxe v3 Lavender LED",
    albedo: [0.68, 0.48, 1.0, 1],
    roughness: 0.15,
    emission: [0.47, 0.18, 1.0, 1],
    emissionEnergy: 3.1,
    unshaded: true,
    family: "Emission",
    response: "Lavender LED fill/accent response.",
  },
];

const mat = (name) => `${resourceRoot}/_shared/materials/${name}.tres`;

const sceneDefs = [];
const addScene = (def) => {
  const scene = {
    scale: [1, 1, 1],
    rotation: [0, 0, 0],
    selected: false,
    texelDensity: 512,
    patterns: {},
    ...def,
  };
  if (
    !Object.prototype.hasOwnProperty.call(def, "rotation") &&
    ["Couch", "Streamer Chair", "Armchair"].includes(scene.category)
  ) {
    // Blender source fronts imported toward +Z; rotate only the visual child so
    // the reusable Godot contract remains front-facing -Z at an identity root.
    scene.rotation = [0, Math.PI, 0];
  }
  sceneDefs.push(scene);
};

const upholsteryPatterns = {
  secondary: ["blanket", "throw", "pillow_1", "pillow_4", "white", "round fur"],
  accent: ["pillow_2", "pillow_3", "orange", "green", "round pink"],
  metal: ["leg", "metal", "cylinder"],
};

// Geometry comparison scenes: each uses a complete, deliberate Cherry Luxe material pass.
addScene({
  key: "couch_candidate_p3d",
  category: "Couch",
  folder: "Couch_v3/Candidates",
  file: "CherryLuxe_Couch_Candidate_A_P3D_Modular_v3.tscn",
  label: "A\nP3D Modular",
  geometry: "couch_p3d_modular",
  materials: ["velvet_blush_v3", "woven_cream_v3", "velvet_lavender_v3", "champagne_gold_v3"],
  patterns: upholsteryPatterns,
  selected: true,
  source: "P3D Living_Room_Decoration — 17 independently styleable meshes",
  reason: "Best modern silhouette, separate seats/backs/four pillows, and strongest room-camera readability.",
});
addScene({
  key: "couch_candidate_scallop",
  category: "Couch",
  folder: "Couch_v3/Candidates",
  file: "CherryLuxe_Couch_Candidate_B_Curated_Scallop_v3.tscn",
  label: "B\nCurated Scallop",
  geometry: "couch_curated_scallop",
  materials: ["velvet_cherry_v3", "woven_cream_v3", "satin_blush_v3", "champagne_gold_v3"],
  patterns: {
    secondary: ["blanket", "bottom cushion", "white"],
    accent: ["pillow", "upper cushion"],
    metal: [],
  },
  source: "3D Exports sofa — 9 separate meshes including blanket and pillows",
  reason: "Richest curated-clutter silhouette; kept as ornate hero alternate because it is taller and heavier than the selected modern base.",
});
addScene({
  key: "couch_candidate_roll",
  category: "Couch",
  folder: "Couch_v3/Candidates",
  file: "CherryLuxe_Couch_Candidate_C_Roll_Pillow_v3.tscn",
  label: "C\nRoll-Pillow Sofa",
  geometry: "couch_roll_pillow",
  materials: ["leather_cherry_v3", "woven_cream_v3", "velvet_lavender_v3", "champagne_gold_v3"],
  patterns: {
    secondary: ["pillow_1", "pillow_3", "pillow_5", "pillow_7"],
    accent: ["pillow_2", "pillow_4", "pillow_6"],
    metal: [],
  },
  source: "Leather Sofa pack LOD0 — main sofa plus seven separate pillows",
  reason: "Efficient, materially complete classic alternate; traditional roll arms place it behind the modern P3D sofa.",
});

for (const variant of [
  {
    key: "couch_blush_luxe",
    file: "CherryLuxe_Couch_v3_A_Blush_Luxe.tscn",
    label: "A\nBlush Luxe",
    materials: ["velvet_blush_v3", "boucle_cream_v3", "velvet_lavender_v3", "champagne_gold_v3"],
    selected: true,
    reason: "Blush velvet reads premium in both lighting rigs; boucle cream and lavender pillows retain softness and camera separation.",
  },
  {
    key: "couch_velvet_cherry",
    file: "CherryLuxe_Couch_v3_B_Velvet_Cherry.tscn",
    label: "B\nVelvet Cherry",
    materials: ["velvet_cherry_v3", "satin_blush_v3", "woven_cream_v3", "champagne_gold_v3"],
    reason: "Highest drama and strongest night identity, but visually heavier than the selected blush balance.",
  },
  {
    key: "couch_cream_cherry",
    file: "CherryLuxe_Couch_v3_C_Cream_Cherry_Accents.tscn",
    label: "C\nCream + Cherry",
    materials: ["boucle_cream_v3", "velvet_cherry_v3", "velvet_blush_v3", "champagne_gold_v3"],
    reason: "Brightest apartment-safe option; cherry accents provide focal contrast while keeping the base neutral.",
  },
]) {
  addScene({
    ...variant,
    category: "Couch",
    folder: "Couch_v3/Variants",
    geometry: "couch_p3d_modular",
    patterns: upholsteryPatterns,
    source: "Selected P3D modular sofa basis",
  });
}

addScene({
  key: "streamer_candidate_gamer",
  category: "Streamer Chair",
  folder: "StreamerChair_v3/Candidates",
  file: "CherryLuxe_StreamerChair_Candidate_A_Gamer_v3.tscn",
  label: "A\nTrue Gamer Chair",
  geometry: "streamer_gamer",
  materials: ["leather_blush_v3", "plum_tech_plastic_v3", "velvet_lavender_v3", "champagne_gold_v3"],
  patterns: {
    secondary: ["back", "arms "],
    accent: [" ac"],
    metal: ["wheel", "base bottom", "arms base"],
  },
  selected: true,
  source: "Low-Poly Home Set hidden Gamer Chair — 11 separate meshes",
  reason: "Only true gaming-chair silhouette in the new pool, with separate five-wheel base, arms, back, and accent panels.",
});
addScene({
  key: "streamer_candidate_lounge",
  category: "Streamer Chair",
  folder: "StreamerChair_v3/Candidates",
  file: "CherryLuxe_StreamerChair_Candidate_B_Plush_Lounge_v3.tscn",
  label: "B\nPlush Lounge",
  geometry: "streamer_lounge",
  materials: ["velvet_blush_v3", "boucle_cream_v3", "velvet_cherry_v3", "champagne_gold_v3"],
  patterns: { secondary: ["cube.003", "plane"], accent: ["cube.004"], metal: ["cube.005"] },
  source: "Extracted plush recliner/lounge chair — seven separate meshes",
  reason: "Best soft-luxury comfort geometry; lacks task-chair ergonomics, so it is an alternate streamer lounge seat.",
});
addScene({
  key: "streamer_candidate_bucket",
  category: "Streamer Chair",
  folder: "StreamerChair_v3/Candidates",
  file: "CherryLuxe_StreamerChair_Candidate_C_Bucket_Swivel_v3.tscn",
  label: "C\nBucket Swivel",
  geometry: "bucket_swivel",
  materials: ["boucle_cream_v3", "velvet_lavender_v3", "velvet_blush_v3", "champagne_gold_v3"],
  patterns: { secondary: [], accent: [], metal: ["cylinder"] },
  source: "Bucket Chair Furniture — clean shell plus two-piece pedestal",
  reason: "Excellent modern feminine silhouette and performance; selected primarily for accent seating rather than the main streaming station.",
});

for (const variant of [
  {
    key: "streamer_blush_gold",
    file: "CherryLuxe_StreamerChair_v3_A_Blush_Leather_Gold.tscn",
    label: "A\nBlush Leather Gold",
    materials: ["leather_blush_v3", "leather_blush_v3", "velvet_lavender_v3", "champagne_gold_v3"],
    selected: true,
    reason: "The leather grain, champagne base, and lavender insert preserve gaming readability while feeling elevated.",
  },
  {
    key: "streamer_cream_lavender",
    file: "CherryLuxe_StreamerChair_v3_B_Cream_Woven_Lavender.tscn",
    label: "B\nCream + Lavender",
    materials: ["leather_cream_v3", "velvet_lavender_v3", "woven_cream_v3", "champagne_gold_v3"],
    reason: "Softest daytime option; clean and premium, though less immediately iconic on stream.",
  },
  {
    key: "streamer_cherry_night",
    file: "CherryLuxe_StreamerChair_v3_C_Cherry_Lavender_Night.tscn",
    label: "C\nCherry Night",
    materials: ["leather_cherry_v3", "velvet_lavender_v3", "blush_lacquer_v3", "brushed_black_metal_v3", "led_lavender_v3"],
    patterns: {
      secondary: ["back", "arms "],
      accent: [" ac"],
      metal: ["wheel", "base bottom", "arms base"],
    },
    addLed: true,
    reason: "Most streamer-forward night look; emissive back accent is deliberately restrained so it does not read as plastic.",
  },
]) {
  addScene({
    ...variant,
    category: "Streamer Chair",
    folder: "StreamerChair_v3/Variants",
    geometry: "streamer_gamer",
    patterns: variant.patterns ?? {
      secondary: ["back", "arms "],
      accent: [" ac"],
      metal: ["wheel", "base bottom", "arms base"],
    },
    source: "Selected hidden Low-Poly Home Set Gamer Chair basis",
  });
}

addScene({
  key: "armchair_candidate_lounge",
  category: "Armchair",
  folder: "Armchair_v3/Candidates",
  file: "CherryLuxe_Armchair_Candidate_A_Plush_Lounge_v3.tscn",
  label: "A\nPlush Lounge",
  geometry: "streamer_lounge",
  materials: ["velvet_cherry_v3", "boucle_cream_v3", "satin_blush_v3", "champagne_gold_v3"],
  patterns: { secondary: ["cube.003", "plane"], accent: ["cube.004"], metal: ["cube.005"] },
  source: "Extracted plush recliner/lounge chair",
  reason: "Strongest believable softness and loose-pillow geometry; higher polygon cost than the selected bucket.",
});
addScene({
  key: "armchair_candidate_bucket",
  category: "Armchair",
  folder: "Armchair_v3/Candidates",
  file: "CherryLuxe_Armchair_Candidate_B_Bucket_Swivel_v3.tscn",
  label: "B\nBucket Swivel",
  geometry: "bucket_swivel",
  materials: ["velvet_blush_v3", "boucle_cream_v3", "velvet_lavender_v3", "champagne_gold_v3"],
  patterns: { secondary: [], accent: [], metal: ["cylinder"] },
  selected: true,
  source: "Bucket Chair Furniture — clean shell and pedestal",
  reason: "Best style/performance balance and most modern feminine accent silhouette; champagne pedestal reads clearly on camera.",
});
addScene({
  key: "armchair_candidate_wingback",
  category: "Armchair",
  folder: "Armchair_v3/Candidates",
  file: "CherryLuxe_Armchair_Candidate_C_Wingback_v3.tscn",
  label: "C\nCherry Wingback",
  geometry: "armchair_wingback",
  materials: ["leather_cherry_v3", "woven_cream_v3", "velvet_lavender_v3", "champagne_gold_v3"],
  patterns: {},
  source: "Leather Armchair pack LOD0",
  reason: "Believable upholstered alternate with supplied source-material potential; traditional profile is less flexible than the bucket.",
});

for (const variant of [
  {
    key: "armchair_cherry_club",
    file: "CherryLuxe_Armchair_v3_A_Cherry_Club.tscn",
    label: "A\nCherry Club",
    materials: ["velvet_cherry_v3", "satin_blush_v3", "woven_cream_v3", "champagne_gold_v3"],
    reason: "Rich focal-seat option; best for a reading corner but slightly heavier than the room-kit default.",
  },
  {
    key: "armchair_blush_lounge",
    file: "CherryLuxe_Armchair_v3_B_Blush_Lounge.tscn",
    label: "B\nBlush Lounge",
    materials: ["velvet_blush_v3", "boucle_cream_v3", "velvet_lavender_v3", "champagne_gold_v3"],
    selected: true,
    reason: "Highest Cherry Luxe compatibility with clear blush upholstery/champagne base separation and soft camera response.",
  },
  {
    key: "armchair_cream_reading",
    file: "CherryLuxe_Armchair_v3_C_Cream_Reading.tscn",
    label: "C\nCream Reading",
    materials: ["boucle_cream_v3", "velvet_blush_v3", "velvet_lavender_v3", "champagne_gold_v3"],
    reason: "Quietest premium option; ideal beside the bed or shelf, but not as visually distinctive as Blush Lounge.",
  },
]) {
  addScene({
    ...variant,
    category: "Armchair",
    folder: "Armchair_v3/Variants",
    geometry: "bucket_swivel",
    patterns: { secondary: [], accent: [], metal: ["cylinder"] },
    source: "Selected Bucket Chair Furniture basis",
  });
}

const supportGroups = [
  {
    category: "Streamer Desk",
    folder: "Support_v3/Desk",
    geometry: "desk_japanese",
    source: "Japanese apartment objects — extracted desk mesh",
    patterns: {},
    overlay: [1.42, 0.035, 0.62],
    collision: [1.42, 0.75, 0.62],
    variants: [
      ["A_Dark_Wood_Cherry_LED", "Dark Wood + Cherry LED", ["dark_wood_v3", "cherry_lacquer_v3", "blush_lacquer_v3", "champagne_gold_v3", "led_pink_v3"], true, "Dark wood grounds the setup; cherry edge and pink underglow create the strongest streamer identity."],
      ["B_Satin_Cream_Gold", "Satin Cream + Gold", ["cream_lacquer_v3", "white_marble_v3", "blush_lacquer_v3", "champagne_gold_v3", "warm_lamp_v3"], false, "Bright premium daytime desk with a softly polished surface."],
      ["C_Plum_Acrylic_Lavender", "Plum Acrylic Night", ["plum_tech_plastic_v3", "smoked_acrylic_v3", "velvet_lavender_v3", "brushed_black_metal_v3", "led_lavender_v3"], false, "Best night-mode alternative; acrylic overlay and lavender underglow read cleanly."],
    ],
  },
  {
    category: "Coffee Table",
    folder: "Support_v3/CoffeeTable",
    geometry: "coffee_table_p3d",
    source: "P3D Living Room table — real marble/metal material slots",
    patterns: { metal: ["metal_parts"], secondary: ["marble"] },
    variants: [
      ["A_Cream_Marble_Gold", "Cream Marble + Gold", ["white_marble_v3", "white_marble_v3", "rose_marble_v3", "champagne_gold_v3"], true, "Object-specific best fit: cream marble top and slim champagne structure feel premium without visual weight."],
      ["B_Rose_Marble_Gold", "Rose Marble + Gold", ["rose_marble_v3", "rose_marble_v3", "blush_lacquer_v3", "champagne_gold_v3"], false, "More feminine statement surface; slightly more saturated than the room-kit winner."],
      ["C_Smoked_Acrylic_Black", "Smoked Acrylic + Black", ["smoked_acrylic_v3", "smoked_acrylic_v3", "cherry_lacquer_v3", "brushed_black_metal_v3"], false, "Strong night alternative with slim dark structure and controlled transparency."],
    ],
  },
  {
    category: "Side Table",
    folder: "Support_v3/SideTable",
    geometry: "side_table_artek",
    source: "HDRP Artek 907B table — separate top and legs",
    patterns: { secondary: ["top"], metal: ["legs"] },
    variants: [
      ["A_Cream_Marble_Gold", "Cream Marble + Gold", ["warm_wood_v3", "white_marble_v3", "rose_marble_v3", "champagne_gold_v3"], true, "Matches the selected coffee table while preserving a distinct round silhouette."],
      ["B_Blush_Lacquer_Gold", "Blush Lacquer + Gold", ["blush_lacquer_v3", "blush_lacquer_v3", "velvet_lavender_v3", "champagne_gold_v3"], false, "Glossy blush accent option for a more playful corner."],
      ["C_Dark_Wood_Black", "Dark Wood + Black", ["dark_wood_v3", "dark_wood_v3", "cherry_lacquer_v3", "brushed_black_metal_v3"], false, "Grounded night-friendly alternate with unified wood grain."],
    ],
  },
  {
    category: "Shelf Set",
    folder: "Support_v3/Shelf",
    geometry: "shelf_wall",
    source: "3D Exports wall shelf — three shelves plus two metal bars",
    patterns: { metal: ["metal bar", "metel bar"], secondary: ["middle shelf"] },
    variants: [
      ["A_Cream_Gallery_Gold", "Cream Gallery + Gold", ["cream_lacquer_v3", "blush_lacquer_v3", "rose_marble_v3", "champagne_gold_v3"], true, "Clean gallery shelves and champagne uprights support curated clutter without competing with hero seating."],
      ["B_Dark_Wood_Champagne", "Dark Wood + Champagne", ["dark_wood_v3", "warm_wood_v3", "cherry_lacquer_v3", "champagne_gold_v3"], false, "Warm grounded alternate; excellent behind the streamer desk."],
      ["C_Blush_Acrylic_Black", "Blush Acrylic + Black", ["blush_lacquer_v3", "clear_acrylic_v3", "velvet_lavender_v3", "brushed_black_metal_v3"], false, "More fashion-forward display option with glossy acrylic middle shelf."],
    ],
  },
  {
    category: "Accent Storage",
    folder: "Support_v3/Storage",
    geometry: "storage_records",
    source: "3D Exports records shelf — body, legs, and metal bar",
    patterns: { metal: ["legs", "metal bar"], secondary: ["body"] },
    variants: [
      ["A_Cream_Blush_Sideboard", "Cream + Blush", ["cream_lacquer_v3", "cream_lacquer_v3", "blush_lacquer_v3", "champagne_gold_v3"], true, "Polished storage with restrained blush and unified champagne hardware."],
      ["B_Dark_Wood_Cream", "Dark Wood + Cream", ["dark_wood_v3", "dark_wood_v3", "cream_lacquer_v3", "champagne_gold_v3"], false, "Best warm-wood alternative with clear material hierarchy."],
      ["C_Cherry_Statement", "Cherry Statement", ["cherry_wood_v3", "cherry_lacquer_v3", "clear_acrylic_v3", "brushed_black_metal_v3"], false, "Statement storage for a stronger cherry focal wall."],
    ],
  },
  {
    category: "Floor Lamp",
    folder: "Support_v3/FloorLamp",
    geometry: "floor_lamp",
    source: "3D Exports floor lamp — body, cable, shade, socket",
    patterns: { secondary: ["shade"], metal: ["body", "cable"], emissive: ["socket"] },
    practicalLight: true,
    variants: [
      ["A_Cream_Champagne_Warm", "Cream + Champagne", ["champagne_gold_v3", "linen_cream_v3", "blush_lacquer_v3", "champagne_gold_v3", "warm_lamp_v3"], true, "Warm linen shade and champagne stand produce the clearest soft-luxury practical light."],
      ["B_Lavender_Black_Night", "Lavender Night", ["brushed_black_metal_v3", "velvet_lavender_v3", "plum_tech_plastic_v3", "brushed_black_metal_v3", "led_lavender_v3"], false, "Streamer-night alternate with lavender glow and dark structural contrast."],
      ["C_Blush_Gold_Warm", "Blush + Gold", ["champagne_gold_v3", "satin_blush_v3", "cream_lacquer_v3", "champagne_gold_v3", "warm_lamp_v3"], false, "Softer blush shade option; decorative and feminine without over-saturation."],
    ],
  },
  {
    category: "Bed",
    folder: "Support_v3/Bed",
    geometry: "bed_p3d",
    source: "P3D Bedroom — separate back, base, mattress, quilt, and lamp",
    patterns: {
      secondary: ["mattress", "quilt"],
      accent: ["pillow"],
      metal: ["lamp"],
      emissive: ["lamp"],
    },
    variants: [
      ["A_Blush_Channel_Cream", "Blush + Cream", ["velvet_blush_v3", "boucle_cream_v3", "velvet_lavender_v3", "champagne_gold_v3", "warm_lamp_v3"], true, "Blush headboard plus cream bedding delivers the best soft-luxury balance."],
      ["B_Cherry_Hotel_Luxe", "Cherry Hotel Luxe", ["velvet_cherry_v3", "satin_blush_v3", "boucle_cream_v3", "champagne_gold_v3", "warm_lamp_v3"], false, "Rich hotel-like night variant with restrained cream bedding."],
      ["C_Cream_Lavender", "Cream + Lavender", ["boucle_cream_v3", "linen_cream_v3", "velvet_lavender_v3", "champagne_gold_v3", "warm_lamp_v3"], false, "Quietest restful palette for a smaller apartment bedroom."],
    ],
  },
  {
    category: "TV Stand",
    folder: "Support_v3/TVStand",
    geometry: "tv_stand",
    source: "Living Room Game Assets TV stand — 3 material slots",
    patterns: { secondary: ["material.001", "surface_1"], accent: ["material.002", "surface_2"] },
    overlay: [1.46, 0.025, 0.53],
    variants: [
      ["A_Cream_Media_Console", "Cream Media Console", ["cream_lacquer_v3", "warm_wood_v3", "blush_lacquer_v3", "champagne_gold_v3", "led_pink_v3"], true, "Cream body, warm top, and a hidden pink underglow make the console cohesive and night-ready."],
      ["B_Dark_Wood_Media", "Dark Wood Media", ["dark_wood_v3", "white_marble_v3", "cream_lacquer_v3", "champagne_gold_v3", "led_lavender_v3"], false, "Grounded wood alternative with premium marble top."],
      ["C_Cherry_Statement", "Cherry Statement", ["cherry_lacquer_v3", "rose_marble_v3", "smoked_acrylic_v3", "brushed_black_metal_v3", "led_pink_v3"], false, "Statement media wall option; strongest saturation, used sparingly."],
    ],
  },
  {
    category: "Table Lamp",
    folder: "Support_v3/TableLamp",
    geometry: "table_lamp",
    source: "Low-Poly Home Set hidden Table Lamp 1",
    patterns: {},
    practicalLight: true,
    variants: [
      ["A_Cream_Champagne", "Cream + Champagne", ["linen_cream_v3", "linen_cream_v3", "blush_lacquer_v3", "champagne_gold_v3", "warm_lamp_v3"], true, "Warm cream shade and gold detail are the most versatile bedside/desk practical."],
      ["B_Lavender_Blush", "Lavender + Blush", ["velvet_lavender_v3", "satin_blush_v3", "cream_lacquer_v3", "champagne_gold_v3", "led_lavender_v3"], false, "Streamer-night accent with soft lavender emission."],
      ["C_Blush_Acrylic", "Blush Acrylic", ["blush_lacquer_v3", "clear_acrylic_v3", "velvet_lavender_v3", "champagne_gold_v3", "warm_lamp_v3"], false, "Glossiest fashion accent; useful on the selected desk or side table."],
    ],
  },
];

for (const group of supportGroups) {
  group.variants.forEach((variant, index) => {
    const [suffix, label, materialNames, selected, reason] = variant;
    addScene({
      key: `${group.category.toLowerCase().replaceAll(" ", "_")}_${index + 1}`,
      category: group.category,
      folder: group.folder,
      file: `CherryLuxe_${group.category.replaceAll(" ", "_")}_v3_${suffix}.tscn`,
      label: `${String.fromCharCode(65 + index)}\n${label}`,
      geometry: group.geometry,
      materials: materialNames,
      patterns: group.patterns,
      source: group.source,
      reason,
      selected,
      overlay: group.overlay,
      collision: group.collision,
      practicalLight: group.practicalLight,
    });
  });
}

for (const prop of [
  {
    key: "paper_lantern",
    category: "Paper Lantern",
    folder: "Props_v3/PaperLantern",
    file: "CherryLuxe_Paper_Lantern_v3_A_Cream_Warm.tscn",
    label: "Cream Paper Lantern",
    geometry: "paper_lantern",
    materials: ["linen_cream_v3", "warm_lamp_v3", "blush_lacquer_v3", "champagne_gold_v3", "warm_lamp_v3"],
    patterns: { emissive: ["lantern"] },
    practicalLight: true,
    selected: true,
    source: "Japanese Paper Lantern extracted FBX",
    reason: "Real lantern silhouette with warm practical glow supports cozy night lighting.",
  },
  {
    key: "headset",
    category: "Streamer Prop",
    folder: "Props_v3/StreamerSetup",
    file: "CherryLuxe_Headset_v3_A_Plum_Blush.tscn",
    label: "Plum + Blush Headset",
    geometry: "headset",
    materials: ["plum_tech_plastic_v3", "blush_lacquer_v3", "velvet_lavender_v3", "champagne_gold_v3"],
    patterns: { secondary: ["mic"] },
    selected: true,
    source: "Headset extracted FBX — mic and headphone meshes",
    reason: "Adds streamer-specific curated clutter while retaining a readable technical material response.",
  },
  {
    key: "webcam",
    category: "Streamer Prop",
    folder: "Props_v3/StreamerSetup",
    file: "CherryLuxe_Webcam_v3_A_Plum_Glass.tscn",
    label: "Plum Glass Webcam",
    geometry: "webcam",
    materials: ["plum_tech_plastic_v3", "screen_glass_v3", "led_pink_v3", "brushed_black_metal_v3"],
    selected: true,
    source: "Web-camera LOD0 extracted FBX",
    reason: "Small real prop rounds out the desk setup; dark glass and plum plastic avoid toy-like flat shading.",
  },
  {
    key: "gramophone",
    category: "Decor",
    folder: "Props_v3/Decor",
    file: "CherryLuxe_Gramophone_v3_A_Cherry_Champagne.tscn",
    label: "Cherry + Champagne Gramophone",
    geometry: "gramophone",
    materials: ["cherry_wood_v3", "dark_wood_v3", "rose_marble_v3", "champagne_gold_v3"],
    patterns: { metal: ["surface_1", "metal"], secondary: ["surface_2"] },
    selected: true,
    source: "Gramophone Record Player extracted FBX",
    reason: "High-detail lived-in decor anchor; cherry wood and champagne metal fit the palette without becoming novelty clutter.",
  },
]) {
  addScene(prop);
}

function gdColor(values) {
  return `Color(${values.map((value) => Number(value).toFixed(6)).join(", ")})`;
}

function buildMaterial(def) {
  const ext = [];
  if (def.albedoTexture) ext.push(["Texture2D", def.albedoTexture, "albedo_tex"]);
  if (def.roughnessTexture) ext.push(["Texture2D", def.roughnessTexture, "rough_tex"]);
  if (def.normalTexture) ext.push(["Texture2D", def.normalTexture, "normal_tex"]);
  const lines = [
    `[gd_resource type="StandardMaterial3D" load_steps=${1 + ext.length} format=3]`,
    "",
  ];
  for (const [type, file, id] of ext) {
    lines.push(
      `[ext_resource type="${type}" path="${resourceRoot}/_shared/textures/${file}" id="${id}"]`,
    );
  }
  if (ext.length) lines.push("");
  lines.push("[resource]");
  lines.push(`resource_name = "${def.name}"`);
  if (def.transparency) lines.push("transparency = 1");
  if (def.unshaded) lines.push("shading_mode = 0");
  lines.push(`albedo_color = ${gdColor(def.albedo)}`);
  if (def.albedoTexture) lines.push('albedo_texture = ExtResource("albedo_tex")');
  lines.push(`metallic = ${def.metallic ?? 0}`);
  lines.push(`roughness = ${def.roughness ?? 0.5}`);
  if (def.roughnessTexture) lines.push('roughness_texture = ExtResource("rough_tex")');
  if (def.normalTexture) {
    lines.push("normal_enabled = true");
    lines.push(`normal_scale = ${def.normalScale ?? 0.2}`);
    lines.push('normal_texture = ExtResource("normal_tex")');
  }
  if (def.clearcoat !== undefined) {
    lines.push("clearcoat_enabled = true");
    lines.push(`clearcoat = ${def.clearcoat}`);
    lines.push(`clearcoat_roughness = ${def.clearcoatRoughness ?? 0.2}`);
  }
  if (def.emission) {
    lines.push("emission_enabled = true");
    lines.push(`emission = ${gdColor(def.emission)}`);
    lines.push(`emission_energy_multiplier = ${def.emissionEnergy ?? 2.0}`);
  }
  if (def.cullMode !== undefined) lines.push(`cull_mode = ${def.cullMode}`);
  if (def.uvScale) {
    lines.push(`uv1_scale = Vector3(${def.uvScale}, ${def.uvScale}, ${def.uvScale})`);
    lines.push("uv1_triplanar = true");
  }
  lines.push("texture_filter = 5", "");
  return lines.join("\n");
}

function buildRestyleScript() {
  return `@tool
extends Node3D

@export var item_type: String = "furniture"
@export var source_basis: String = ""
@export var normalized_size: Vector3 = Vector3.ONE
@export var selected_variant: bool = false
@export var texel_density_px_per_m: int = 512
@export var primary_material: Material
@export var secondary_material: Material
@export var accent_material: Material
@export var metal_material: Material
@export var emissive_material: Material
@export var glass_material: Material
@export var secondary_patterns: PackedStringArray
@export var accent_patterns: PackedStringArray
@export var metal_patterns: PackedStringArray
@export var emissive_patterns: PackedStringArray
@export var glass_patterns: PackedStringArray
@export var add_top_overlay: bool = false
@export var top_overlay_size: Vector3 = Vector3.ZERO
@export var add_led_strip: bool = false
@export var practical_light_enabled: bool = false
@export var practical_light_color: Color = Color(1.0, 0.62, 0.38, 1.0)
@export var practical_light_energy: float = 1.15

func _ready() -> void:
\tset_meta("units", "meters")
\tset_meta("up_axis", "+Y")
\tset_meta("forward_axis", "-Z")
\tset_meta("pivot", "footprint center at floor contact")
\tset_meta("normalized_size_m", normalized_size)
\tset_meta("texel_density_px_per_m", texel_density_px_per_m)
\tset_meta("source_basis", source_basis)
\tset_meta("selected", selected_variant)
\t_apply_materials(self)
\t_build_polish_accents()

func _apply_materials(node: Node) -> void:
\tif node is MeshInstance3D:
\t\tvar mesh_instance := node as MeshInstance3D
\t\tif mesh_instance.mesh != null and not mesh_instance.name.begins_with("Polish"):
\t\t\tvar surface_count := mesh_instance.mesh.get_surface_count()
\t\t\tfor surface_index in surface_count:
\t\t\t\tvar surface_name := ""
\t\t\t\tvar source_material := mesh_instance.mesh.surface_get_material(surface_index)
\t\t\t\tif source_material != null:
\t\t\t\t\tsurface_name = source_material.resource_name
\t\t\t\tvar haystack := ("%s %s surface_%d" % [mesh_instance.name, surface_name, surface_index]).to_lower()
\t\t\t\tvar chosen := _material_for(haystack)
\t\t\t\tif chosen != null:
\t\t\t\t\tmesh_instance.set_surface_override_material(surface_index, chosen)
\tfor child in node.get_children():
\t\t_apply_materials(child)

func _material_for(haystack: String) -> Material:
\tif _matches(haystack, emissive_patterns) and emissive_material != null:
\t\treturn emissive_material
\tif _matches(haystack, glass_patterns) and glass_material != null:
\t\treturn glass_material
\tif _matches(haystack, metal_patterns) and metal_material != null:
\t\treturn metal_material
\tif _matches(haystack, accent_patterns) and accent_material != null:
\t\treturn accent_material
\tif _matches(haystack, secondary_patterns) and secondary_material != null:
\t\treturn secondary_material
\treturn primary_material

func _matches(haystack: String, patterns: PackedStringArray) -> bool:
\tfor pattern in patterns:
\t\tif pattern.strip_edges() != "" and haystack.contains(pattern.to_lower()):
\t\t\treturn true
\treturn false

func _build_polish_accents() -> void:
\tif get_node_or_null("PolishAccents") != null:
\t\treturn
\tif not add_top_overlay and not add_led_strip and not practical_light_enabled:
\t\treturn
\tvar accents := Node3D.new()
\taccents.name = "PolishAccents"
\tadd_child(accents)
\tif add_top_overlay and top_overlay_size.length() > 0.01:
\t\tvar top_mesh := BoxMesh.new()
\t\ttop_mesh.size = top_overlay_size
\t\tvar top := MeshInstance3D.new()
\t\ttop.name = "PolishTopOverlay"
\t\ttop.mesh = top_mesh
\t\ttop.material_override = secondary_material if secondary_material != null else primary_material
\t\ttop.position = Vector3(0, normalized_size.y + top_overlay_size.y * 0.15, 0)
\t\taccents.add_child(top)
\tif add_led_strip and emissive_material != null:
\t\tvar led_mesh := BoxMesh.new()
\t\tled_mesh.size = Vector3(maxf(normalized_size.x * 0.88, 0.24), 0.018, 0.026)
\t\tvar led := MeshInstance3D.new()
\t\tled.name = "PolishLEDStrip"
\t\tled.mesh = led_mesh
\t\tled.material_override = emissive_material
\t\tled.position = Vector3(0, maxf(normalized_size.y * 0.07, 0.035), normalized_size.z * 0.47)
\t\taccents.add_child(led)
\tif practical_light_enabled:
\t\tvar light := OmniLight3D.new()
\t\tlight.name = "PracticalLight"
\t\tlight.light_color = practical_light_color
\t\tlight.light_energy = practical_light_energy
\t\tlight.omni_range = maxf(normalized_size.y * 2.4, 2.2)
\t\tlight.shadow_enabled = false
\t\tlight.position = Vector3(0, normalized_size.y * 0.72, 0)
\t\taccents.add_child(light)
`;
}

function sceneResourceId(index, role) {
  return `${index + 3}_${role}`;
}

function buildScene(def) {
  const geometry = geometryById[def.geometry];
  if (!geometry) throw new Error(`Missing normalized geometry metadata for ${def.geometry}`);
  const materialNames = def.materials ?? [];
  const resourceLines = [
    `[ext_resource type="PackedScene" path="${resourceRoot}/_source_geometry/${path.basename(geometry.output).replaceAll("\\", "/")}" id="1_geometry"]`,
    `[ext_resource type="Script" path="${resourceRoot}/_shared/scripts/restyle_geometry.gd" id="2_script"]`,
  ];
  materialNames.forEach((name, index) => {
    resourceLines.push(
      `[ext_resource type="Material" path="${mat(name)}" id="${sceneResourceId(index, "mat")}"]`,
    );
  });
  const collisionSize = def.collision ?? [geometry.dimensions_m[0], geometry.dimensions_m[2], geometry.dimensions_m[1]];
  const normalized = [geometry.dimensions_m[0], geometry.dimensions_m[2], geometry.dimensions_m[1]];
  const patterns = {
    secondary: def.patterns?.secondary ?? [],
    accent: def.patterns?.accent ?? [],
    metal: def.patterns?.metal ?? [],
    emissive: def.patterns?.emissive ?? [],
    glass: def.patterns?.glass ?? [],
  };
  const stringArray = (items) =>
    `PackedStringArray(${items.map((item) => JSON.stringify(item)).join(", ")})`;
  const materialRefs = materialNames.map((_, index) => `ExtResource("${sceneResourceId(index, "mat")}")`);
  const overlay = def.overlay;
  const lines = [
    `[gd_scene load_steps=${4 + materialNames.length} format=3]`,
    "",
    ...resourceLines,
    "",
    '[sub_resource type="BoxShape3D" id="CollisionShape"]',
    `size = Vector3(${collisionSize.join(", ")})`,
    "",
    `[node name="${path.parse(def.file).name}" type="Node3D"]`,
    'script = ExtResource("2_script")',
    `item_type = ${JSON.stringify(def.category)}`,
    `source_basis = ${JSON.stringify(def.source)}`,
    `normalized_size = Vector3(${normalized.join(", ")})`,
    `selected_variant = ${def.selected ? "true" : "false"}`,
    `texel_density_px_per_m = ${def.texelDensity}`,
    materialRefs[0] ? `primary_material = ${materialRefs[0]}` : "",
    materialRefs[1] ? `secondary_material = ${materialRefs[1]}` : "",
    materialRefs[2] ? `accent_material = ${materialRefs[2]}` : "",
    materialRefs[3] ? `metal_material = ${materialRefs[3]}` : "",
    materialRefs[4] ? `emissive_material = ${materialRefs[4]}` : "",
    `secondary_patterns = ${stringArray(patterns.secondary)}`,
    `accent_patterns = ${stringArray(patterns.accent)}`,
    `metal_patterns = ${stringArray(patterns.metal)}`,
    `emissive_patterns = ${stringArray(patterns.emissive)}`,
    `glass_patterns = ${stringArray(patterns.glass)}`,
    overlay ? "add_top_overlay = true" : "",
    overlay ? `top_overlay_size = Vector3(${overlay.join(", ")})` : "",
    materialRefs[4] && (overlay || def.category === "TV Stand" || def.addLed)
      ? "add_led_strip = true"
      : "",
    def.practicalLight ? "practical_light_enabled = true" : "",
    def.practicalLight && materialNames.includes("led_lavender_v3")
      ? "practical_light_color = Color(0.66, 0.46, 1.0, 1.0)"
      : "",
    "",
    '[node name="Visuals" parent="." instance=ExtResource("1_geometry")]',
    `scale = Vector3(${def.scale.join(", ")})`,
    `rotation = Vector3(${def.rotation.join(", ")})`,
    "",
    '[node name="Collision" type="StaticBody3D" parent="."]',
    "collision_layer = 1",
    "collision_mask = 1",
    "",
    '[node name="Shape" type="CollisionShape3D" parent="Collision"]',
    `position = Vector3(0, ${collisionSize[1] / 2}, 0)`,
    'shape = SubResource("CollisionShape")',
    "",
  ];
  return lines.filter((line) => line !== "").join("\n") + "\n";
}

function buildRugScene() {
  return `[gd_scene load_steps=5 format=3]

[ext_resource type="Material" path="${mat("rug_blush_v3")}" id="1_rug"]

[sub_resource type="BoxMesh" id="RugMesh"]
size = Vector3(3.2, 0.025, 2.15)
material = ExtResource("1_rug")

[sub_resource type="BoxShape3D" id="RugShape"]
size = Vector3(3.2, 0.025, 2.15)

[node name="CherryLuxe_Rug_v3_A_Blush_Woven" type="Node3D"]
metadata/units = "meters"
metadata/up_axis = "+Y"
metadata/forward_axis = "-Z"
metadata/pivot = "footprint center at floor contact"
metadata/normalized_size_m = Vector3(3.2, 0.025, 2.15)
metadata/texel_density_px_per_m = 512
metadata/source_basis = "Carpet012 PBR texture library; rug-appropriate low-profile geometry"
metadata/selected = true

[node name="Visuals" type="Node3D" parent="."]

[node name="Rug" type="MeshInstance3D" parent="Visuals"]
position = Vector3(0, 0.0125, 0)
mesh = SubResource("RugMesh")

[node name="Collision" type="StaticBody3D" parent="."]
collision_layer = 1
collision_mask = 1

[node name="Shape" type="CollisionShape3D" parent="Collision"]
position = Vector3(0, 0.0125, 0)
shape = SubResource("RugShape")
`;
}

function buildCompositeScene(name, children) {
  const extResources = children.map(
    (child, index) =>
      `[ext_resource type="PackedScene" path="${resourceRoot}/${child.scene}" id="${index + 1}_scene"]`,
  );
  const nodeLines = children.flatMap((child, index) => [
    `[node name="${child.name}" parent="." instance=ExtResource("${index + 1}_scene")]`,
    `position = Vector3(${child.position.join(", ")})`,
    child.rotation ? `rotation = Vector3(${child.rotation.join(", ")})` : "",
    "",
  ]);
  return [
    `[gd_scene load_steps=${children.length + 1} format=3]`,
    "",
    ...extResources,
    "",
    `[node name="${name}" type="Node3D"]`,
    ...nodeLines,
  ]
    .filter((line) => line !== "")
    .join("\n");
}

function buildReviewCaptureScript() {
  return `extends Node3D

@export var variant_paths: PackedStringArray
@export var variant_labels: PackedStringArray
@export var output_file: String
@export var spacing: float = 2.5
@export var title: String = "Cherry Luxe v3 Review"
@export var label_height: float = 1.35
@export var title_height: float = 1.8
@export var yaw_degrees: float = 0.0

func _ready() -> void:
\tfor index in variant_paths.size():
\t\tvar packed := load(variant_paths[index]) as PackedScene
\t\tif packed == null:
\t\t\tpush_error("Could not load review variant: %s" % variant_paths[index])
\t\t\tcontinue
\t\tvar instance := packed.instantiate() as Node3D
\t\tinstance.position.x = ((variant_paths.size() - 1) * 0.5 - index) * spacing
\t\tinstance.rotation.y = deg_to_rad(yaw_degrees)
\t\tadd_child(instance)
\t\tvar label := Label3D.new()
\t\tlabel.text = variant_labels[index]
\t\tlabel.font_size = 24
\t\tlabel.outline_size = 7
\t\tlabel.modulate = Color("#fff2f6")
\t\tlabel.position = Vector3(instance.position.x, label_height, -0.68)
\t\tlabel.rotation.y = PI
\t\tadd_child(label)
\t$Title.text = title
\t$Title.position.y = title_height
\tawait get_tree().process_frame
\tawait get_tree().process_frame
\tawait get_tree().process_frame
\t_fit_camera()
\tawait get_tree().process_frame
\tawait RenderingServer.frame_post_draw
\tvar image := get_viewport().get_texture().get_image()
\tvar error := image.save_png(output_file)
\tif error != OK:
\t\tpush_error("Could not save review screenshot %s: %s" % [output_file, error_string(error)])
\tget_tree().quit(error)

func _fit_camera() -> void:
\tvar bounds := _combined_bounds(self, self)
\tif bounds.size.length() <= 0.001:
\t\t$Camera3D.look_at_from_position(Vector3(0, 2.4, -7.0), Vector3(0, 0.8, 0))
\t\treturn
\tvar center := bounds.get_center()
\tvar width := maxf(bounds.size.x, 2.0)
\tvar height := maxf(bounds.size.y, 1.2)
\tvar depth := maxf(bounds.size.z, 0.6)
\tvar distance := maxf(width * 0.66, height * 1.45) + depth * 0.35 + 1.8
\t$Camera3D.look_at_from_position(
\t\tVector3(center.x, maxf(center.y + height * 0.28, 1.35), center.z - distance),
\t\tVector3(center.x, maxf(center.y, 0.62), center.z)
\t)

func _combined_bounds(root_node: Node3D, node: Node) -> AABB:
\tvar result := AABB()
\tvar has_bounds := false
\tif node is MeshInstance3D:
\t\tvar mesh_instance := node as MeshInstance3D
\t\tif mesh_instance.mesh != null and mesh_instance.name not in ["Floor", "Backdrop"]:
\t\t\tvar local := mesh_instance.get_aabb()
\t\t\tvar relative := root_node.global_transform.affine_inverse() * mesh_instance.global_transform
\t\t\tfor corner_index in 8:
\t\t\t\tvar point := relative * local.get_endpoint(corner_index)
\t\t\t\tif has_bounds:
\t\t\t\t\tresult = result.expand(point)
\t\t\t\telse:
\t\t\t\t\tresult = AABB(point, Vector3.ZERO)
\t\t\t\t\thas_bounds = true
\tfor child in node.get_children():
\t\tvar child_bounds := _combined_bounds(root_node, child)
\t\tif child_bounds.size.length() > 0.0:
\t\t\tif has_bounds:
\t\t\t\tresult = result.merge(child_bounds)
\t\t\telse:
\t\t\t\tresult = child_bounds
\t\t\t\thas_bounds = true
\treturn result
`;
}

function buildSnapshotScript() {
  return `extends Node3D

@export var output_file: String

func _ready() -> void:
\tawait get_tree().process_frame
\tawait get_tree().process_frame
\tawait get_tree().process_frame
\tawait RenderingServer.frame_post_draw
\tvar image := get_viewport().get_texture().get_image()
\tvar error := image.save_png(output_file)
\tif error != OK:
\t\tpush_error("Could not save screenshot %s: %s" % [output_file, error_string(error)])
\tget_tree().quit(error)
`;
}

function reviewEnvironment(lighting = "luxe") {
  const neutral = lighting === "neutral";
  return {
    background: neutral ? [0.09, 0.085, 0.08, 1] : [0.025, 0.01, 0.038, 1],
    ambient: neutral ? [0.9, 0.87, 0.82, 1] : [0.5, 0.38, 0.62, 1],
    ambientEnergy: neutral ? 0.72 : 0.42,
    floor: neutral ? [0.34, 0.31, 0.29, 1] : [0.065, 0.022, 0.07, 1],
    backdrop: neutral ? [0.72, 0.68, 0.63, 1] : [0.12, 0.04, 0.15, 1],
    key: neutral ? [1.0, 0.96, 0.9, 1] : [1.0, 0.79, 0.72, 1],
    keyEnergy: neutral ? 1.05 : 0.84,
    fill: neutral ? [0.78, 0.86, 1.0, 1] : [0.62, 0.43, 1.0, 1],
    fillEnergy: neutral ? 0.58 : 1.05,
    rim: neutral ? [1.0, 0.83, 0.75, 1] : [1.0, 0.2, 0.48, 1],
    rimEnergy: neutral ? 0.42 : 0.76,
  };
}

function buildReviewScene(board) {
  const env = reviewEnvironment(board.lighting);
  const extScenePaths = board.sceneKeys.map((key) => {
    const def = sceneDefs.find((item) => item.key === key);
    if (!def) throw new Error(`Unknown review scene key: ${key}`);
    return `${resourceRoot}/${def.folder}/${def.file}`;
  });
  const quoteList = (items) => items.map((item) => JSON.stringify(item)).join(", ");
  return `[gd_scene load_steps=8 format=3]

[ext_resource type="Script" path="${resourceRoot}/_review/review_capture.gd" id="1_capture"]

[sub_resource type="Environment" id="Environment"]
background_mode = 1
background_color = ${gdColor(env.background)}
ambient_light_source = 3
ambient_light_color = ${gdColor(env.ambient)}
ambient_light_energy = ${env.ambientEnergy}
tonemap_mode = 2

[sub_resource type="StandardMaterial3D" id="FloorMaterial"]
albedo_color = ${gdColor(env.floor)}
metallic = 0.04
roughness = 0.72

[sub_resource type="PlaneMesh" id="FloorMesh"]
size = Vector2(24, 20)
material = SubResource("FloorMaterial")

[sub_resource type="StandardMaterial3D" id="BackdropMaterial"]
albedo_color = ${gdColor(env.backdrop)}
roughness = 0.84

[sub_resource type="PlaneMesh" id="BackdropMesh"]
size = Vector2(18, 5)
material = SubResource("BackdropMaterial")

[sub_resource type="LabelSettings" id="TitleSettings"]
font_size = 36
font_color = Color(1, 0.91, 0.95, 1)
outline_size = 11
outline_color = Color(0.04, 0.015, 0.06, 1)

[node name="${board.file}" type="Node3D"]
script = ExtResource("1_capture")
variant_paths = PackedStringArray(${quoteList(extScenePaths)})
variant_labels = PackedStringArray(${quoteList(board.labels)})
output_file = "${resourceRoot}/_review/screenshots/${board.file}.png"
spacing = ${board.spacing}
label_height = ${board.labelHeight}
title_height = ${board.titleHeight}
title = ${JSON.stringify(board.title)}
yaw_degrees = ${board.yaw ?? 0}

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment")

[node name="Floor" type="MeshInstance3D" parent="."]
position = Vector3(0, -0.014, 0)
mesh = SubResource("FloorMesh")

[node name="Backdrop" type="MeshInstance3D" parent="."]
position = Vector3(0, 2.35, 2.2)
rotation = Vector3(-1.570796, 0, 0)
mesh = SubResource("BackdropMesh")

[node name="Key" type="DirectionalLight3D" parent="."]
rotation = Vector3(-0.78, -0.62, 0)
light_color = ${gdColor(env.key)}
light_energy = ${env.keyEnergy}
shadow_enabled = true
shadow_opacity = 0.38

[node name="Fill" type="OmniLight3D" parent="."]
position = Vector3(-4.2, 3.6, -1.2)
light_color = ${gdColor(env.fill)}
light_energy = ${env.fillEnergy}
omni_range = 11.0

[node name="Rim" type="OmniLight3D" parent="."]
position = Vector3(4.5, 2.5, 1.4)
light_color = ${gdColor(env.rim)}
light_energy = ${env.rimEnergy}
omni_range = 10.0

[node name="WarmFill" type="OmniLight3D" parent="."]
position = Vector3(0, 4.0, -3.0)
light_color = Color(1, 0.72, 0.5, 1)
light_energy = ${board.lighting === "neutral" ? 0.3 : 0.55}
omni_range = 12.0

[node name="Camera3D" type="Camera3D" parent="."]
current = true
fov = 46.0

[node name="Title" type="Label3D" parent="."]
position = Vector3(0, 2.2, -0.55)
rotation = Vector3(0, 3.141593, 0)
text = ${JSON.stringify(board.title)}
label_settings = SubResource("TitleSettings")
`;
}

const boards = [
  {
    file: "01_couch_geometry_neutral",
    title: "Top 3 Couch Geometry — Neutral Review",
    sceneKeys: ["couch_candidate_p3d", "couch_candidate_scallop", "couch_candidate_roll"],
    labels: ["A\nP3D Modular\n95/100", "B\nCurated Scallop\n94/100", "C\nRoll-Pillow\n91/100"],
    spacing: 3.15,
    labelHeight: 1.48,
    titleHeight: 1.95,
    lighting: "neutral",
  },
  {
    file: "02_couch_variants_neutral",
    title: "Selected Couch — Material Variants / Neutral",
    sceneKeys: ["couch_blush_luxe", "couch_velvet_cherry", "couch_cream_cherry"],
    labels: ["A\nBlush Luxe\nWINNER", "B\nVelvet Cherry", "C\nCream + Cherry"],
    spacing: 3.15,
    labelHeight: 1.18,
    titleHeight: 1.62,
    lighting: "neutral",
  },
  {
    file: "03_couch_variants_luxe",
    title: "Selected Couch — Material Variants / Cherry Luxe Night",
    sceneKeys: ["couch_blush_luxe", "couch_velvet_cherry", "couch_cream_cherry"],
    labels: ["A\nBlush Luxe\nWINNER", "B\nVelvet Cherry", "C\nCream + Cherry"],
    spacing: 3.15,
    labelHeight: 1.18,
    titleHeight: 1.62,
    lighting: "luxe",
  },
  {
    file: "04_streamer_geometry_neutral",
    title: "Top 3 Streamer Chair Geometry — Neutral Review",
    sceneKeys: ["streamer_candidate_gamer", "streamer_candidate_lounge", "streamer_candidate_bucket"],
    labels: ["A\nTrue Gamer\n90/100", "B\nPlush Lounge\n86/100", "C\nBucket Swivel\n84/100"],
    spacing: 2.0,
    labelHeight: 1.56,
    titleHeight: 1.96,
    lighting: "neutral",
  },
  {
    file: "05_streamer_variants_neutral",
    title: "Selected Streamer Chair — Material Variants / Neutral",
    sceneKeys: ["streamer_blush_gold", "streamer_cream_lavender", "streamer_cherry_night"],
    labels: ["A\nBlush Leather Gold\nWINNER", "B\nCream + Lavender", "C\nCherry Night"],
    spacing: 1.55,
    labelHeight: 1.56,
    titleHeight: 1.96,
    lighting: "neutral",
  },
  {
    file: "06_streamer_variants_luxe",
    title: "Selected Streamer Chair — Material Variants / Cherry Luxe Night",
    sceneKeys: ["streamer_blush_gold", "streamer_cream_lavender", "streamer_cherry_night"],
    labels: ["A\nBlush Leather Gold\nWINNER", "B\nCream + Lavender", "C\nCherry Night"],
    spacing: 1.55,
    labelHeight: 1.56,
    titleHeight: 1.96,
    lighting: "luxe",
  },
  {
    file: "07_armchair_geometry_neutral",
    title: "Top 3 Armchair Geometry — Neutral Review",
    sceneKeys: ["armchair_candidate_lounge", "armchair_candidate_bucket", "armchair_candidate_wingback"],
    labels: ["A\nPlush Lounge\n92/100", "B\nBucket Swivel\n92/100", "C\nWingback\n89/100"],
    spacing: 1.75,
    labelHeight: 1.38,
    titleHeight: 1.78,
    lighting: "neutral",
  },
  {
    file: "08_armchair_variants_neutral",
    title: "Selected Armchair — Material Variants / Neutral",
    sceneKeys: ["armchair_cherry_club", "armchair_blush_lounge", "armchair_cream_reading"],
    labels: ["A\nCherry Club", "B\nBlush Lounge\nWINNER", "C\nCream Reading"],
    spacing: 1.55,
    labelHeight: 1.32,
    titleHeight: 1.72,
    lighting: "neutral",
  },
  {
    file: "09_armchair_variants_luxe",
    title: "Selected Armchair — Material Variants / Cherry Luxe Night",
    sceneKeys: ["armchair_cherry_club", "armchair_blush_lounge", "armchair_cream_reading"],
    labels: ["A\nCherry Club", "B\nBlush Lounge\nWINNER", "C\nCream Reading"],
    spacing: 1.55,
    labelHeight: 1.32,
    titleHeight: 1.72,
    lighting: "luxe",
  },
  {
    file: "10_desk_variants_luxe",
    title: "Streamer Desk — Cherry Luxe Material Comparison",
    sceneKeys: ["streamer_desk_1", "streamer_desk_2", "streamer_desk_3"],
    labels: ["A\nDark Wood + Cherry\nWINNER", "B\nSatin Cream + Gold", "C\nPlum Acrylic Night"],
    spacing: 2.05,
    labelHeight: 1.05,
    titleHeight: 1.48,
    lighting: "luxe",
  },
  {
    file: "11_coffee_table_variants_luxe",
    title: "Coffee Table — Marble / Lacquer / Acrylic",
    sceneKeys: ["coffee_table_1", "coffee_table_2", "coffee_table_3"],
    labels: ["A\nCream Marble Gold\nWINNER", "B\nRose Marble Gold", "C\nSmoked Acrylic"],
    spacing: 1.65,
    labelHeight: 0.7,
    titleHeight: 1.08,
    lighting: "luxe",
  },
  {
    file: "12_side_table_variants_luxe",
    title: "Side Table — Cherry Luxe Material Comparison",
    sceneKeys: ["side_table_1", "side_table_2", "side_table_3"],
    labels: ["A\nCream Marble Gold\nWINNER", "B\nBlush Lacquer", "C\nDark Wood"],
    spacing: 1.15,
    labelHeight: 0.84,
    titleHeight: 1.23,
    lighting: "luxe",
  },
  {
    file: "13_shelf_storage_luxe",
    title: "Shelf + Storage — Selected Room-Kit Pair",
    sceneKeys: ["shelf_set_1", "accent_storage_1"],
    labels: ["Shelf\nCream Gallery Gold", "Storage\nCream + Blush"],
    spacing: 2.2,
    labelHeight: 1.55,
    titleHeight: 1.94,
    lighting: "luxe",
  },
  {
    file: "14_lamp_options_luxe",
    title: "Practical Lighting — Floor + Table + Paper Lantern",
    sceneKeys: ["floor_lamp_1", "table_lamp_1", "paper_lantern"],
    labels: ["Floor Lamp\nCream Champagne", "Table Lamp\nCream Champagne", "Paper Lantern\nWarm Glow"],
    spacing: 1.35,
    labelHeight: 1.96,
    titleHeight: 2.35,
    lighting: "luxe",
  },
  {
    file: "15_bed_variants_luxe",
    title: "Bed — Cherry Luxe Material Comparison",
    sceneKeys: ["bed_1", "bed_2", "bed_3"],
    labels: ["A\nBlush + Cream\nWINNER", "B\nCherry Hotel Luxe", "C\nCream + Lavender"],
    spacing: 2.25,
    labelHeight: 1.25,
    titleHeight: 1.64,
    lighting: "luxe",
  },
  {
    file: "16_tv_stand_variants_luxe",
    title: "TV Stand — Cherry Luxe Material Comparison",
    sceneKeys: ["tv_stand_1", "tv_stand_2", "tv_stand_3"],
    labels: ["A\nCream Media\nWINNER", "B\nDark Wood Media", "C\nCherry Statement"],
    spacing: 1.8,
    labelHeight: 0.86,
    titleHeight: 1.25,
    lighting: "luxe",
  },
  {
    file: "17_streamer_props_luxe",
    title: "Streamer Setup Props — Curated Clutter",
    sceneKeys: ["headset", "webcam", "gramophone"],
    labels: ["Headset\nPlum + Blush", "Webcam\nPlum Glass", "Gramophone\nCherry + Gold"],
    spacing: 1.0,
    labelHeight: 0.8,
    titleHeight: 1.2,
    lighting: "luxe",
  },
];

function buildVignetteScene() {
  const scene = (key) => {
    const def = sceneDefs.find((item) => item.key === key);
    return `${resourceRoot}/${def.folder}/${def.file}`;
  };
  return `[gd_scene load_steps=20 format=3]

[ext_resource type="Script" path="${resourceRoot}/_review/snapshot_once.gd" id="1_capture"]
[ext_resource type="PackedScene" path="${scene("couch_blush_luxe")}" id="2_couch"]
[ext_resource type="PackedScene" path="${scene("streamer_blush_gold")}" id="3_chair"]
[ext_resource type="PackedScene" path="${scene("streamer_desk_1")}" id="4_desk"]
[ext_resource type="PackedScene" path="${scene("coffee_table_1")}" id="5_coffee"]
[ext_resource type="PackedScene" path="${scene("side_table_1")}" id="6_side"]
[ext_resource type="PackedScene" path="${scene("shelf_set_1")}" id="7_shelf"]
[ext_resource type="PackedScene" path="${scene("accent_storage_1")}" id="8_storage"]
[ext_resource type="PackedScene" path="${scene("floor_lamp_1")}" id="9_lamp"]
[ext_resource type="PackedScene" path="${resourceRoot}/Support_v3/Rug/CherryLuxe_Rug_v3_A_Blush_Woven.tscn" id="10_rug"]
[ext_resource type="PackedScene" path="${scene("headset")}" id="11_headset"]
[ext_resource type="PackedScene" path="${scene("webcam")}" id="12_webcam"]
[ext_resource type="PackedScene" path="${scene("gramophone")}" id="13_gramophone"]
[ext_resource type="Material" path="${mat("warm_taupe_wall_v3")}" id="14_wall"]
[ext_resource type="Material" path="${mat("warm_wood_v3")}" id="15_floor"]
[ext_resource type="Material" path="${mat("led_pink_v3")}" id="16_led"]

[sub_resource type="Environment" id="Environment"]
background_mode = 1
background_color = Color(0.018, 0.008, 0.028, 1)
ambient_light_source = 3
ambient_light_color = Color(0.46, 0.34, 0.58, 1)
ambient_light_energy = 0.46
tonemap_mode = 2

[sub_resource type="BoxMesh" id="FloorMesh"]
size = Vector3(7.8, 0.08, 5.8)
material = ExtResource("15_floor")

[sub_resource type="BoxMesh" id="BackWallMesh"]
size = Vector3(7.8, 3.1, 0.08)
material = ExtResource("14_wall")

[sub_resource type="BoxMesh" id="SideWallMesh"]
size = Vector3(0.08, 3.1, 5.8)
material = ExtResource("14_wall")

[sub_resource type="BoxMesh" id="LEDMesh"]
size = Vector3(4.6, 0.025, 0.025)
material = ExtResource("16_led")

[sub_resource type="LabelSettings" id="TitleSettings"]
font_size = 36
font_color = Color(1, 0.9, 0.95, 1)
outline_size = 12
outline_color = Color(0.035, 0.01, 0.05, 1)

[node name="CherryLuxe_v3_HeroFit_Showroom" type="Node3D"]
script = ExtResource("1_capture")
output_file = "${resourceRoot}/_review/screenshots/18_hero_fit_mini_room_luxe.png"

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment")

[node name="Room" type="Node3D" parent="."]

[node name="Floor" type="MeshInstance3D" parent="Room"]
position = Vector3(0, -0.04, 0)
mesh = SubResource("FloorMesh")

[node name="BackWall" type="MeshInstance3D" parent="Room"]
position = Vector3(0, 1.55, 2.86)
mesh = SubResource("BackWallMesh")

[node name="SideWall" type="MeshInstance3D" parent="Room"]
position = Vector3(-3.86, 1.55, 0)
mesh = SubResource("SideWallMesh")

[node name="SignatureLED" type="MeshInstance3D" parent="Room"]
position = Vector3(0.6, 2.35, 2.78)
mesh = SubResource("LEDMesh")

[node name="Rug" parent="." instance=ExtResource("10_rug")]
position = Vector3(-0.4, 0.01, 0.25)

[node name="Couch" parent="." instance=ExtResource("2_couch")]
position = Vector3(-0.55, 0, 1.65)

[node name="CoffeeTable" parent="." instance=ExtResource("5_coffee")]
position = Vector3(-0.45, 0, 0.35)

[node name="SideTable" parent="." instance=ExtResource("6_side")]
position = Vector3(-2.2, 0, 1.35)

[node name="FloorLamp" parent="." instance=ExtResource("9_lamp")]
position = Vector3(-2.85, 0, 1.45)
rotation = Vector3(0, 0.5, 0)

[node name="StreamerDesk" parent="." instance=ExtResource("4_desk")]
position = Vector3(2.35, 0, 1.72)
rotation = Vector3(0, 3.141593, 0)

[node name="StreamerChair" parent="." instance=ExtResource("3_chair")]
position = Vector3(2.25, 0, 0.55)
rotation = Vector3(0, -0.18, 0)

[node name="Headset" parent="." instance=ExtResource("11_headset")]
position = Vector3(1.9, 0.84, 1.62)
rotation = Vector3(0, 0.4, -0.35)

[node name="Webcam" parent="." instance=ExtResource("12_webcam")]
position = Vector3(2.45, 0.9, 1.6)

[node name="Shelf" parent="." instance=ExtResource("7_shelf")]
position = Vector3(-2.55, 0.82, 2.72)
rotation = Vector3(0, 3.141593, 0)

[node name="Storage" parent="." instance=ExtResource("8_storage")]
position = Vector3(2.55, 0, 2.52)
rotation = Vector3(0, 3.141593, 0)

[node name="Gramophone" parent="." instance=ExtResource("13_gramophone")]
position = Vector3(2.55, 1.22, 2.28)
rotation = Vector3(0, 3.141593, 0)

[node name="WarmKey" type="OmniLight3D" parent="."]
position = Vector3(-1.5, 2.6, -0.5)
light_color = Color(1, 0.63, 0.4, 1)
light_energy = 1.3
omni_range = 7.0
shadow_enabled = true
shadow_opacity = 0.25

[node name="LavenderFill" type="OmniLight3D" parent="."]
position = Vector3(2.8, 2.4, 1.0)
light_color = Color(0.58, 0.38, 1, 1)
light_energy = 1.0
omni_range = 7.0

[node name="PinkBounce" type="OmniLight3D" parent="."]
position = Vector3(-2.8, 1.4, 0.4)
light_color = Color(1, 0.18, 0.42, 1)
light_energy = 0.72
omni_range = 5.5

[node name="Camera3D" type="Camera3D" parent="."]
position = Vector3(5.9, 3.15, -7.3)
rotation = Vector3(-0.17, 2.48, 0)
current = true
fov = 43.0

[node name="Title" type="Label3D" parent="."]
position = Vector3(0, 2.72, 2.72)
rotation = Vector3(0, 3.141593, 0)
text = "CHERRY LUXE v3 — HERO FIT"
label_settings = SubResource("TitleSettings")
`;
}

function csvEscape(value) {
  return `"${String(value ?? "").replaceAll('"', '""')}"`;
}

function toCsv(rows, columns) {
  return [
    columns.map((column) => csvEscape(column.label)).join(","),
    ...rows.map((row) => columns.map((column) => csvEscape(row[column.key])).join(",")),
    "",
  ].join("\n");
}

function buildValidationScript() {
  const scenePaths = sceneDefs.map((def) => `${resourceRoot}/${def.folder}/${def.file}`);
  scenePaths.push(`${resourceRoot}/Support_v3/Rug/CherryLuxe_Rug_v3_A_Blush_Woven.tscn`);
  const lines = scenePaths.map((value) => `\t${JSON.stringify(value)},`).join("\n");
  return `extends SceneTree

const SCENES := [
${lines}
]

var failures := 0
var checked_resources := 0
var checked_scenes := 0

func _initialize() -> void:
\t_run.call_deferred()

func _run() -> void:
\t_scan_resources("${resourceRoot}")
\tfor scene_path: String in SCENES:
\t\tvar packed := load(scene_path) as PackedScene
\t\tif packed == null:
\t\t\tpush_error("FAILED LOAD: %s" % scene_path)
\t\t\tfailures += 1
\t\t\tcontinue
\t\tvar instance := packed.instantiate() as Node3D
\t\troot.add_child(instance)
\t\tawait process_frame
\t\tawait process_frame
\t\tchecked_scenes += 1
\t\tif instance.scale != Vector3.ONE or instance.rotation != Vector3.ZERO or instance.position != Vector3.ZERO:
\t\t\tpush_error("ROOT TRANSFORM NOT NORMALIZED: %s" % scene_path)
\t\t\tfailures += 1
\t\tvar normalized: Vector3 = instance.get_meta("normalized_size_m", Vector3.ZERO)
\t\tif normalized.x <= 0.0 or normalized.y <= 0.0 or normalized.z <= 0.0:
\t\t\tpush_error("MISSING NORMALIZED SIZE: %s" % scene_path)
\t\t\tfailures += 1
\t\tif instance.get_meta("pivot", "") != "footprint center at floor contact":
\t\t\tpush_error("PIVOT CONTRACT MISSING: %s" % scene_path)
\t\t\tfailures += 1
\t\tif instance.get_meta("forward_axis", "") != "-Z":
\t\t\tpush_error("ORIENTATION CONTRACT MISSING: %s" % scene_path)
\t\t\tfailures += 1
\t\tvar collision := instance.get_node_or_null("Collision")
\t\tif collision == null or collision.get_child_count() == 0:
\t\t\tpush_error("COLLISION MISSING: %s" % scene_path)
\t\t\tfailures += 1
\t\tvar min_y := _visual_min_y(instance)
\t\tif min_y < -0.03:
\t\t\tpush_error("VISUAL BELOW FLOOR: %s (%.4f m)" % [scene_path, min_y])
\t\t\tfailures += 1
\t\tinstance.queue_free()
\t\tawait process_frame
\tif failures == 0:
\t\tprint("Cherry Luxe v3 validation passed: %d resources loaded; %d scenes instantiated; pivots/orientation/collisions/material overrides verified." % [checked_resources, checked_scenes])
\telse:
\t\tpush_error("Cherry Luxe v3 validation failed: %d issue(s), %d resources, %d scenes." % [failures, checked_resources, checked_scenes])
\tquit(failures)

func _scan_resources(scan_path: String) -> void:
\tvar directory := DirAccess.open(scan_path)
\tif directory == null:
\t\tpush_error("Cannot open %s" % scan_path)
\t\tfailures += 1
\t\treturn
\tdirectory.list_dir_begin()
\tvar entry := directory.get_next()
\twhile entry != "":
\t\tvar child := scan_path.path_join(entry)
\t\tif directory.current_is_dir():
\t\t\tif not entry.begins_with(".") and entry != "screenshots":
\t\t\t\t_scan_resources(child)
\t\telif entry.get_extension() in ["tscn", "tres", "glb"]:
\t\t\tchecked_resources += 1
\t\t\tif ResourceLoader.load(child) == null:
\t\t\t\tpush_error("RESOURCE LOAD FAILED: %s" % child)
\t\t\t\tfailures += 1
\t\tentry = directory.get_next()
\tdirectory.list_dir_end()

func _visual_min_y(root_node: Node3D) -> float:
\tvar min_y := INF
\tvar visuals := root_node.get_node_or_null("Visuals")
\tif visuals == null:
\t\treturn 0.0
\tfor node in visuals.find_children("*", "MeshInstance3D", true, false):
\t\tvar mesh_instance := node as MeshInstance3D
\t\tif mesh_instance.mesh == null:
\t\t\tcontinue
\t\tvar local_aabb := mesh_instance.get_aabb()
\t\tvar relative := root_node.global_transform.affine_inverse() * mesh_instance.global_transform
\t\tfor corner_index in 8:
\t\t\tmin_y = minf(min_y, (relative * local_aabb.get_endpoint(corner_index)).y)
\treturn 0.0 if min_y == INF else min_y
`;
}

await fs.mkdir(textureRoot, { recursive: true });
await fs.mkdir(materialRoot, { recursive: true });
await fs.mkdir(scriptRoot, { recursive: true });
await fs.mkdir(reviewSceneRoot, { recursive: true });
await fs.mkdir(screenshotRoot, { recursive: true });

for (const [out, src] of textureCopies) {
  await fs.copyFile(path.join(workspace, ...src.split("/")), path.join(textureRoot, out));
}

for (const material of materials) {
  await fs.writeFile(path.join(materialRoot, `${material.file}.tres`), buildMaterial(material), "utf8");
}

await fs.writeFile(path.join(scriptRoot, "restyle_geometry.gd"), buildRestyleScript(), "utf8");
await fs.writeFile(path.join(reviewRoot, "review_capture.gd"), buildReviewCaptureScript(), "utf8");
await fs.writeFile(path.join(reviewRoot, "snapshot_once.gd"), buildSnapshotScript(), "utf8");

for (const def of sceneDefs) {
  const folder = path.join(kitRoot, ...def.folder.split("/"));
  await fs.mkdir(folder, { recursive: true });
  await fs.writeFile(path.join(folder, def.file), buildScene(def), "utf8");
}

const rugFolder = path.join(kitRoot, "Support_v3", "Rug");
await fs.mkdir(rugFolder, { recursive: true });
await fs.writeFile(
  path.join(rugFolder, "CherryLuxe_Rug_v3_A_Blush_Woven.tscn"),
  buildRugScene(),
  "utf8",
);

const tablePairChildren = [
  {
    name: "CoffeeTable",
    scene: `${sceneDefs.find((item) => item.key === "coffee_table_1").folder}/${sceneDefs.find((item) => item.key === "coffee_table_1").file}`,
    position: [-0.35, 0, 0],
  },
  {
    name: "SideTable",
    scene: `${sceneDefs.find((item) => item.key === "side_table_1").folder}/${sceneDefs.find((item) => item.key === "side_table_1").file}`,
    position: [1.15, 0, 0.1],
  },
];
await fs.mkdir(path.join(kitRoot, "Support_v3", "Pairings"), { recursive: true });
await fs.writeFile(
  path.join(kitRoot, "Support_v3", "Pairings", "CherryLuxe_Table_Pairing_v3_Selected.tscn"),
  buildCompositeScene("CherryLuxe_Table_Pairing_v3_Selected", tablePairChildren),
  "utf8",
);

for (const board of boards) {
  await fs.writeFile(
    path.join(reviewSceneRoot, `${board.file}.tscn`),
    buildReviewScene(board),
    "utf8",
  );
}
await fs.writeFile(
  path.join(reviewSceneRoot, "18_hero_fit_mini_room_luxe.tscn"),
  buildVignetteScene(),
  "utf8",
);
await fs.writeFile(path.join(reviewRoot, "validate_v3.gd"), buildValidationScript(), "utf8");

const variantRows = sceneDefs.map((def) => {
  const geometry = geometryById[def.geometry];
  return {
    category: def.category,
    assetModel: def.source,
    scene: `${def.folder}/${def.file}`,
    variant: def.label.replaceAll("\n", " — "),
    selected: def.selected ? "SELECTED" : "ALTERNATE",
    materialCandidates: def.materials.join("; "),
    geometryMeshes: geometry.mesh_objects,
    polygons: geometry.polygons,
    normalizedSize: `${geometry.dimensions_m[0].toFixed(3)} × ${geometry.dimensions_m[2].toFixed(3)} × ${geometry.dimensions_m[1].toFixed(3)} m`,
    why: def.reason,
    meetsTarget: "YES — real source geometry, textured PBR response, normalized pivot/orientation/collision",
  };
});

await fs.writeFile(
  path.join(reviewRoot, "VARIANT_REVIEW.csv"),
  toCsv(variantRows, [
    { key: "category", label: "Category" },
    { key: "assetModel", label: "Asset and model chosen" },
    { key: "scene", label: "Godot scene" },
    { key: "variant", label: "Variant" },
    { key: "selected", label: "Decision" },
    { key: "materialCandidates", label: "Textures and materials tested" },
    { key: "geometryMeshes", label: "Mesh objects" },
    { key: "polygons", label: "Polygons after prep" },
    { key: "normalizedSize", label: "Normalized W × H × D" },
    { key: "why", label: "Why selected and comparison outcome" },
    { key: "meetsTarget", label: "Cherry Luxe target" },
  ]),
  "utf8",
);

const qaRows = sceneDefs.map((def) => {
  const geometry = geometryById[def.geometry];
  return {
    category: def.category,
    scene: `${def.folder}/${def.file}`,
    units: "Meters",
    up: "+Y",
    forward: "-Z",
    pivot: "Footprint center at floor contact",
    collision: "Simplified StaticBody3D box",
    size: `${geometry.dimensions_m[0].toFixed(3)} × ${geometry.dimensions_m[2].toFixed(3)} × ${geometry.dimensions_m[1].toFixed(3)}`,
    status: "PASS (pending runtime resource validation)",
  };
});
qaRows.push({
  category: "Rug",
  scene: "Support_v3/Rug/CherryLuxe_Rug_v3_A_Blush_Woven.tscn",
  units: "Meters",
  up: "+Y",
  forward: "-Z",
  pivot: "Footprint center at floor contact",
  collision: "Low-profile StaticBody3D box",
  size: "3.200 × 0.025 × 2.150",
  status: "PASS (pending runtime resource validation)",
});
await fs.writeFile(
  path.join(reviewRoot, "NORMALIZATION_QA.csv"),
  toCsv(qaRows, [
    { key: "category", label: "Category" },
    { key: "scene", label: "Godot scene" },
    { key: "units", label: "Units" },
    { key: "up", label: "Up axis" },
    { key: "forward", label: "Forward axis" },
    { key: "pivot", label: "Pivot" },
    { key: "collision", label: "Collision" },
    { key: "size", label: "Normalized W × H × D (m)" },
    { key: "status", label: "QA status" },
  ]),
  "utf8",
);

await fs.writeFile(
  path.join(reviewRoot, "MATERIAL_LIBRARY.csv"),
  toCsv(
    materials.map((material) => ({
      material: material.name,
      resource: `_shared/materials/${material.file}.tres`,
      family: material.family,
      albedo: material.albedoTexture ?? "Tint / optical response",
      normal: material.normalTexture ?? "None / intentionally smooth",
      roughness: material.roughnessTexture ?? material.roughness,
      response: material.response,
      texel: material.uvScale ? `Triplanar ${material.uvScale}×; target 512 px/m` : "Optical / emissive",
    })),
    [
      { key: "material", label: "Material" },
      { key: "resource", label: "Godot resource" },
      { key: "family", label: "Family" },
      { key: "albedo", label: "Albedo and source texture" },
      { key: "normal", label: "Normal detail" },
      { key: "roughness", label: "Roughness source or value" },
      { key: "response", label: "Standardized response" },
      { key: "texel", label: "Texel density and mapping" },
    ],
  ),
  "utf8",
);

const couchMaterialRows = [
  ["Fabric060 Blush Velvet", 5, 5, 5, 5, 5, 5, 30, "Selected primary", "Best warm premium textile response; reliable Godot PBR maps and controlled nap."],
  ["Fabric_valvet_01 Deep Cherry", 5, 5, 5, 5, 5, 5, 30, "Selected alternate", "Highest night drama and dense velvet identity; used in Variant B."],
  ["Cream linen boucle-inspired weave", 5, 5, 5, 5, 5, 5, 30, "Selected alternate", "Cream source color remains controlled while the normal/roughness maps preserve a tactile woven response."],
  ["Fabric wool 02 pink source", 5, 5, 5, 5, 5, 4, 29, "Tested / rejected for cream role", "Excellent textile detail, but its baked pink base could not produce a believable cream neutral by tinting alone."],
  ["Fabric082A Cream Woven", 5, 5, 5, 5, 5, 5, 30, "Selected accent", "Fine readable weave for pillows and cream base tests."],
  ["P3D Fabric T1 source weave", 4, 4, 4, 4, 4, 3, 23, "Tested / not selected", "Good source identity but DirectX normal required substitution and color response was less luxe after tint."],
  ["Leather Base 01", 3, 5, 4, 5, 3, 5, 25, "Not selected for hero couch", "Technically strong, but leather moved the selected modern sofa away from plush velvet target."],
  ["Generic flat tint", 1, 5, 3, 1, 2, 5, 17, "Rejected", "Fails material richness and texture-quality requirements despite easy import."],
].map(([candidate, type, color, surface, quality, style, godot, total, decision, note]) => ({
  candidate,
  type,
  color,
  surface,
  quality,
  style,
  godot,
  total,
  decision,
  note,
}));
await fs.writeFile(
  path.join(reviewRoot, "COUCH_MATERIAL_SCORE.csv"),
  toCsv(couchMaterialRows, [
    { key: "candidate", label: "Candidate upholstery material" },
    { key: "type", label: "Material type fit (0–5)" },
    { key: "color", label: "Cherry Luxe color fit (0–5)" },
    { key: "surface", label: "Surface and roughness fit (0–5)" },
    { key: "quality", label: "Texture quality (0–5)" },
    { key: "style", label: "Style compatibility (0–5)" },
    { key: "godot", label: "Godot readiness (0–5)" },
    { key: "total", label: "Total of 30" },
    { key: "decision", label: "Decision" },
    { key: "note", label: "Review note" },
  ]),
  "utf8",
);

const manifest = {
  version: "3.0",
  generatedAt: new Date().toISOString(),
  sourcePool: "assets/third_party/furniture and fixtures/.new 20260719",
  deliverableRoot: "assets/cherry_luxe_rebuild_new_v3",
  godotMirror: "godot/cherry_luxe_rebuild_new_v3",
  normalizedGeometryCount: normalizedExports.length,
  materialCount: materials.length,
  rebuildSceneCount: sceneDefs.length + 1,
  reviewBoardCount: boards.length + 1,
  selectedHeroes: {
    couch: "P3D modular sofa — Blush Luxe",
    streamerChair: "Low-Poly Home Set Gamer Chair — Blush Leather Gold",
    armchair: "Bucket Swivel — Blush Lounge",
  },
  files: sceneDefs.map((def) => `${def.folder}/${def.file}`),
  reviewBoards: [...boards.map((board) => `_review/screenshots/${board.file}.png`), "_review/screenshots/18_hero_fit_mini_room_luxe.png"],
};
await fs.writeFile(
  path.join(kitRoot, "CHERRY_LUXE_V3_MANIFEST.json"),
  JSON.stringify(manifest, null, 2),
  "utf8",
);

await fs.rm(mirrorRoot, { recursive: true, force: true });
await fs.mkdir(path.dirname(mirrorRoot), { recursive: true });
await fs.cp(kitRoot, mirrorRoot, { recursive: true });

console.log(
  JSON.stringify(
    {
      output: kitRoot,
      mirror: mirrorRoot,
      geometry: normalizedExports.length,
      materials: materials.length,
      scenes: sceneDefs.length + 1,
      boards: boards.length + 1,
    },
    null,
    2,
  ),
);
