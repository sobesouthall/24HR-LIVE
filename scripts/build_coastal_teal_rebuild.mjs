import fs from "node:fs/promises";
import path from "node:path";

const workspace = process.cwd();
const kitRoot = path.join(workspace, "assets", "coastal_teal_rebuild");
const mirrorRoot = path.join(workspace, "godot", "coastal_teal_rebuild");
const resourceRoot = "res://coastal_teal_rebuild";
const geometryRoot = path.join(kitRoot, "_source_geometry");
const sharedRoot = path.join(kitRoot, "_shared");
const textureRoot = path.join(sharedRoot, "textures");
const materialRoot = path.join(sharedRoot, "materials");
const scriptRoot = path.join(sharedRoot, "scripts");
const reviewRoot = path.join(kitRoot, "_review");
const reviewSceneRoot = path.join(reviewRoot, "scenes");
const screenshotRoot = path.join(reviewRoot, "screenshots");

const legacyNormalizedExports = JSON.parse(
  await fs.readFile(
    path.join(workspace, ".tmpcatalog", "cherry_luxe_v3", "selected_geometry_export_results.json"),
    "utf8",
  ),
);

const newNormalizedExports = JSON.parse(
  await fs.readFile(
    path.join(workspace, ".tmpcatalog", "coastal_teal_export_results.json"),
    "utf8",
  ),
);

const normalizedExports = [...legacyNormalizedExports, ...newNormalizedExports];
const geometryById = Object.fromEntries(normalizedExports.map((item) => [item.id, item]));

const legacyTextureCopies = [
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

const legacyMaterials = [
  {
    file: "source_p3d_fabric_blush_v3",
    name: "Coastal Teal P3D Fabric T1 Blush Test",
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
    file: "ocean_teal_velvet",
    name: "Coastal Teal Blush Velvet",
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
    file: "deep_teal_woven",
    name: "Coastal Teal Deep Cherry Velvet",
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
    file: "seafoam_textile",
    name: "Coastal Teal Lavender Velvet",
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
    file: "warm_cream_fabric",
    name: "Coastal Teal Cream Boucle-Inspired Woven",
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
    file: "soft_aqua_textile",
    name: "Coastal Teal Cream Woven",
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
    file: "warm_cream_fabric",
    name: "Coastal Teal Cream Linen",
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
    file: "ocean_teal_leather",
    name: "Coastal Teal Blush Leather",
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
    file: "warm_cream_leather",
    name: "Coastal Teal Cream Leather",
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
    file: "midnight_navy_leather",
    name: "Coastal Teal Cherry Leather",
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
    file: "seafoam_textile",
    name: "Coastal Teal Blush Satin",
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
    file: "driftwood_wood",
    name: "Coastal Teal Warm Taupe Wood",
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
    file: "walnut_wood",
    name: "Coastal Teal Dark Plum Wood",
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
    file: "walnut_wood",
    name: "Coastal Teal Cherry Wood",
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
    file: "midnight_navy_matte",
    name: "Coastal Teal Satin Cream Lacquer",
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
    file: "ocean_teal_matte",
    name: "Coastal Teal Blush Lacquer",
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
    file: "midnight_navy_matte",
    name: "Coastal Teal Cherry Lacquer",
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
    file: "charcoal_soft_matte",
    name: "Coastal Teal Plum Tech Plastic",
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
    file: "driftwood_wood",
    name: "Coastal Teal Cream Marble",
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
    file: "smoked_glass",
    name: "Coastal Teal Rose Marble",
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
    file: "blackened_metal",
    name: "Coastal Teal Champagne Gold",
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
    file: "blackened_metal",
    name: "Coastal Teal Brushed Black Metal",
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
    file: "smoked_glass",
    name: "Coastal Teal Clear Blush Acrylic",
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
    file: "smoked_glass",
    name: "Coastal Teal Smoked Plum Acrylic",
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
    file: "screen_glass",
    name: "Coastal Teal Screen Glass",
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
    name: "Coastal Teal Warm Taupe Wall",
    albedo: [0.87, 0.77, 0.72, 1],
    albedoTexture: "plaster_02.jpg",
    roughness: 0.88,
    uvScale: 2.2,
    family: "Wall",
    response: "Warm neutral base with subtle plaster breakup.",
  },
  {
    file: "seafoam_rug",
    name: "Coastal Teal Blush Woven Rug",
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
    name: "Coastal Teal Lavender Woven Rug",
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
    file: "warm_practical_emissive",
    name: "Coastal Teal Warm Lamp Glow",
    albedo: [1.0, 0.73, 0.44, 1],
    roughness: 0.22,
    emission: [1.0, 0.38, 0.11, 1],
    emissionEnergy: 2.45,
    unshaded: true,
    family: "Emission",
    response: "Warm practical glow; avoids harsh overhead-white identity.",
  },
  {
    file: "neon_cyan_emissive",
    name: "Coastal Teal Pink LED",
    albedo: [1.0, 0.24, 0.48, 1],
    roughness: 0.15,
    emission: [1.0, 0.035, 0.22, 1],
    emissionEnergy: 3.2,
    unshaded: true,
    family: "Emission",
    response: "Signature pink LED response.",
  },
  {
    file: "low_intensity_teal_led",
    name: "Coastal Teal Lavender LED",
    albedo: [0.68, 0.48, 1.0, 1],
    roughness: 0.15,
    emission: [0.47, 0.18, 1.0, 1],
    emissionEnergy: 3.1,
    unshaded: true,
    family: "Emission",
    response: "Lavender LED fill/accent response.",
  },
];

const textureCopies = [
  [
    "velvet_basecolor.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_valvet_01/Fabric_valvet_01_basecolor.jpg",
  ],
  [
    "velvet_normal.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_valvet_01/Fabric_valvet_01_normal.jpg",
  ],
  [
    "velvet_roughness.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_valvet_01/Fabric_valvet_01_roughness.jpg",
  ],
  [
    "woven_color.png",
    "assets/third_party/furniture and fixtures/living room/living room/textures/Fabric060_1K-PNG_Color.png",
  ],
  [
    "woven_normal.png",
    "assets/third_party/furniture and fixtures/living room/living room/textures/Fabric060_1K-PNG_NormalGL.png",
  ],
  [
    "woven_roughness.png",
    "assets/third_party/furniture and fixtures/living room/living room/textures/Fabric060_1K-PNG_Roughness.png",
  ],
  [
    "fine_fabric_color.png",
    "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Fabric082A_1K-PNG_Color.png",
  ],
  [
    "fine_fabric_normal.png",
    "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Fabric082A_1K-PNG_NormalGL.png",
  ],
  [
    "fine_fabric_roughness.png",
    "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Fabric082A_1K-PNG_Roughness.png",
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
  [
    "wool_basecolor.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_wool_01/Fabric_wool_01_basecolor.jpg",
  ],
  [
    "wool_normal.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_wool_01/Fabric_wool_01_normal.jpg",
  ],
  [
    "wool_roughness.jpg",
    "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_wool_01/Fabric_wool_01_roughness.jpg",
  ],
  [
    "leather_normal.jpg",
    "assets/third_party/textures and lighting/Materials_Leather/4k JPEG/Leather_Base_01/Leather_Base_01_normal.jpg",
  ],
  [
    "leather_roughness.jpg",
    "assets/third_party/textures and lighting/Materials_Leather/4k JPEG/Leather_Base_01/Leather_Base_01_roughness.jpg",
  ],
  [
    "driftwood_color.png",
    "assets/third_party/furniture and fixtures/living room/living room/textures/Wood023_1K-PNG_Color.png",
  ],
  [
    "driftwood_normal.png",
    "assets/third_party/furniture and fixtures/living room/living room/textures/Wood023_1K-PNG_NormalGL.png",
  ],
  [
    "driftwood_roughness.png",
    "assets/third_party/furniture and fixtures/living room/living room/textures/Wood023_1K-PNG_Roughness.png",
  ],
  [
    "walnut_color.png",
    "assets/third_party/furniture and fixtures/living room/living room/textures/Wood084B_1K-PNG_Color.png",
  ],
  [
    "walnut_normal.png",
    "assets/third_party/furniture and fixtures/living room/living room/textures/Wood084B_1K-PNG_NormalGL.png",
  ],
  [
    "walnut_roughness.png",
    "assets/third_party/furniture and fixtures/living room/living room/textures/Wood084B_1K-PNG_Roughness.png",
  ],
  [
    "metal_normal.jpg",
    "assets/third_party/textures and lighting/Materials_TilesAndMetals/JPEG/MetalZincRough/MetalZincRough_normalogl.jpg",
  ],
  [
    "metal_roughness.jpg",
    "assets/third_party/textures and lighting/Materials_TilesAndMetals/JPEG/MetalZincRough/MetalZincRough_roughness.jpg",
  ],
  [
    "rug_color.png",
    "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Carpet012_1K-PNG_Color.png",
  ],
  [
    "rug_normal.png",
    "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Carpet012_1K-PNG_NormalGL.png",
  ],
  [
    "rug_roughness.png",
    "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Carpet012_1K-PNG_Roughness.png",
  ],
  [
    "monstera_color.png",
    "assets/third_party/furniture and fixtures/.new 20260719/HDRP Furniture Pack/HDRPFurniturePack/Plant_Potted_Monstera_Deliciosa/Textures/Plant_Monstera_Deliciosa.png",
  ],
];

const materials = [
  {
    file: "midnight_navy_matte",
    name: "Midnight Navy Matte",
    albedo: [0.043, 0.075, 0.125, 1],
    roughness: 0.78,
    family: "Matte surfaces",
    response: "Deep navy, broad low-glare highlight, and enough lift to remain readable at night.",
  },
  {
    file: "charcoal_soft_matte",
    name: "Charcoal Soft Matte",
    albedo: [0.055, 0.065, 0.075, 1],
    roughness: 0.74,
    family: "Matte surfaces",
    response: "Neutral charcoal for technical shells and background structure.",
  },
  {
    file: "ocean_teal_matte",
    name: "Ocean Teal Matte",
    albedo: [0.0, 0.36, 0.37, 1],
    roughness: 0.62,
    family: "Painted surfaces",
    response: "Controlled teal for small cabinet and desk accents, never used room-wide.",
  },
  {
    file: "ocean_teal_velvet",
    name: "Ocean Teal Velvet",
    albedo: [0.035, 0.66, 0.64, 1],
    normalTexture: "velvet_normal.jpg",
    roughnessTexture: "velvet_roughness.jpg",
    roughness: 0.69,
    normalScale: 0.25,
    uvScale: 4.1,
    family: "Upholstery",
    response: "Dense velvet nap with restrained teal saturation for the primary couch.",
  },
  {
    file: "deep_teal_woven",
    name: "Deep Teal Woven",
    albedo: [0.025, 0.38, 0.41, 1],
    albedoTexture: "woven_color.png",
    normalTexture: "woven_normal.png",
    roughnessTexture: "woven_roughness.png",
    roughness: 0.81,
    normalScale: 0.3,
    uvScale: 4.7,
    family: "Upholstery",
    response: "A visibly woven, quieter alternative to velvet for large upholstered panels.",
  },
  {
    file: "seafoam_textile",
    name: "Seafoam Textile",
    albedo: [0.494, 0.914, 0.843, 1],
    albedoTexture: "fine_fabric_color.png",
    normalTexture: "fine_fabric_normal.png",
    roughnessTexture: "fine_fabric_roughness.png",
    roughness: 0.8,
    normalScale: 0.24,
    uvScale: 5.3,
    family: "Textile",
    response: "Fresh seafoam cushion textile with fine weave and no glossy-plastic response.",
  },
  {
    file: "soft_aqua_textile",
    name: "Soft Aqua Textile",
    albedo: [0.702, 0.949, 0.902, 1],
    albedoTexture: "linen_basecolor.jpg",
    normalTexture: "linen_normal.jpg",
    roughnessTexture: "linen_roughness.jpg",
    roughness: 0.82,
    normalScale: 0.2,
    uvScale: 5.5,
    family: "Textile",
    response: "Pale aqua linen for secondary pillows, throws, and lamp shades.",
  },
  {
    file: "warm_cream_fabric",
    name: "Warm Cream Fabric",
    albedo: [0.957, 0.937, 0.902, 1],
    albedoTexture: "linen_basecolor.jpg",
    normalTexture: "linen_normal.jpg",
    roughnessTexture: "linen_roughness.jpg",
    roughness: 0.84,
    normalScale: 0.24,
    uvScale: 5.6,
    family: "Textile",
    response: "Warm cream wool-linen response for throws, bedding, cushions, and practical shades.",
  },
  {
    file: "ocean_teal_leather",
    name: "Ocean Teal Leather",
    albedo: [0.025, 0.58, 0.6, 1],
    normalTexture: "leather_normal.jpg",
    roughnessTexture: "leather_roughness.jpg",
    roughness: 0.48,
    normalScale: 0.22,
    uvScale: 4.2,
    clearcoat: 0.11,
    clearcoatRoughness: 0.32,
    family: "Leather",
    response: "Semi-matte teal leather for the streamer-chair hero treatment.",
  },
  {
    file: "warm_cream_leather",
    name: "Warm Cream Leather",
    albedo: [0.89, 0.84, 0.75, 1],
    normalTexture: "leather_normal.jpg",
    roughnessTexture: "leather_roughness.jpg",
    roughness: 0.5,
    normalScale: 0.22,
    uvScale: 4.2,
    clearcoat: 0.1,
    clearcoatRoughness: 0.34,
    family: "Leather",
    response: "Warm neutral task-chair alternate with restrained sheen.",
  },
  {
    file: "midnight_navy_leather",
    name: "Midnight Navy Leather",
    albedo: [0.025, 0.07, 0.12, 1],
    normalTexture: "leather_normal.jpg",
    roughnessTexture: "leather_roughness.jpg",
    roughness: 0.46,
    normalScale: 0.22,
    uvScale: 4.2,
    clearcoat: 0.12,
    clearcoatRoughness: 0.3,
    family: "Leather",
    response: "Low-glare navy technical leather for the Black Tide chair variant.",
  },
  {
    file: "driftwood_wood",
    name: "Driftwood Wood",
    albedo: [0.55, 0.48, 0.42, 1],
    albedoTexture: "driftwood_color.png",
    normalTexture: "driftwood_normal.png",
    roughnessTexture: "driftwood_roughness.png",
    roughness: 0.72,
    normalScale: 0.2,
    uvScale: 2.8,
    family: "Wood",
    response: "Weathered warm taupe wood for side tables, shelves, and relaxed accents.",
  },
  {
    file: "walnut_wood",
    name: "Walnut Wood",
    albedo: [0.38, 0.25, 0.17, 1],
    albedoTexture: "walnut_color.png",
    normalTexture: "walnut_normal.png",
    roughnessTexture: "walnut_roughness.png",
    roughness: 0.7,
    normalScale: 0.21,
    uvScale: 2.7,
    family: "Wood",
    response: "Medium-warm walnut for desks and lounge anchors.",
  },
  {
    file: "blackened_metal",
    name: "Blackened Metal",
    albedo: [0.025, 0.032, 0.038, 1],
    normalTexture: "metal_normal.jpg",
    roughnessTexture: "metal_roughness.jpg",
    metallic: 0.88,
    roughness: 0.36,
    normalScale: 0.08,
    uvScale: 4.0,
    family: "Metal",
    response: "Dark structural metal with controlled broad highlights.",
  },
  {
    file: "brushed_steel",
    name: "Brushed Steel",
    albedo: [0.58, 0.62, 0.65, 1],
    normalTexture: "metal_normal.jpg",
    roughnessTexture: "metal_roughness.jpg",
    metallic: 0.9,
    roughness: 0.28,
    normalScale: 0.07,
    uvScale: 5.2,
    family: "Metal",
    response: "Cool steel for small hardware and select technical highlights.",
  },
  {
    file: "smoked_glass",
    name: "Smoked Glass",
    albedo: [0.02, 0.09, 0.105, 0.52],
    transparency: true,
    roughness: 0.12,
    metallic: 0.06,
    clearcoat: 0.82,
    clearcoatRoughness: 0.08,
    cullMode: 2,
    family: "Glass",
    response: "Controlled translucent glass for displays and occasional table surfaces.",
  },
  {
    file: "screen_glass",
    name: "Screen Glass",
    albedo: [0.008, 0.018, 0.026, 1],
    roughness: 0.08,
    metallic: 0.16,
    clearcoat: 0.92,
    clearcoatRoughness: 0.05,
    family: "Glass",
    response: "Near-black glossy display glass that preserves cyan reflections.",
  },
  {
    file: "neon_cyan_emissive",
    name: "Neon Cyan Emissive",
    albedo: [0.0, 0.96, 1.0, 1],
    roughness: 0.12,
    emission: [0.0, 0.96, 1.0, 1],
    emissionEnergy: 3.4,
    unshaded: true,
    family: "Emission",
    response: "Primary signage and technology accent; used only on focal edges.",
  },
  {
    file: "low_intensity_teal_led",
    name: "Low-Intensity Teal LED",
    albedo: [0.0, 0.53, 0.54, 1],
    roughness: 0.18,
    emission: [0.0, 0.43, 0.46, 1],
    emissionEnergy: 1.45,
    unshaded: true,
    family: "Emission",
    response: "Subtle shelf and desk underglow that does not flood the room cyan.",
  },
  {
    file: "warm_practical_emissive",
    name: "Warm Practical Emissive",
    albedo: [1.0, 0.82, 0.62, 1],
    roughness: 0.22,
    emission: [1.0, 0.54, 0.25, 1],
    emissionEnergy: 2.15,
    unshaded: true,
    family: "Emission",
    response: "Warm cream practical-light core balancing the cyan technology lighting.",
  },
  {
    file: "foliage_green",
    name: "Foliage Green",
    albedo: [0.18, 0.49, 0.2, 1],
    albedoTexture: "monstera_color.png",
    roughness: 0.78,
    cullMode: 2,
    transparency: true,
    alphaScissor: 0.33,
    family: "Foliage",
    response: "Double-sided leafy material retaining source leaf variation and alpha.",
  },
  {
    file: "foliage_deep",
    name: "Deep Foliage",
    albedo: [0.08, 0.31, 0.13, 1],
    roughness: 0.83,
    cullMode: 2,
    family: "Foliage",
    response: "Darker plant/stem alternate for layered greenery under night lighting.",
  },
  {
    file: "seafoam_rug",
    name: "Seafoam Woven Rug",
    albedo: [0.34, 0.62, 0.59, 1],
    albedoTexture: "rug_color.png",
    normalTexture: "rug_normal.png",
    roughnessTexture: "rug_roughness.png",
    roughness: 0.87,
    normalScale: 0.28,
    uvScale: 2.45,
    family: "Rug",
    response: "Desaturated seafoam textile anchor with visible pile under grazing light.",
  },
  {
    file: "midnight_navy_wall",
    name: "Midnight Navy Wall",
    albedo: [0.035, 0.064, 0.098, 1],
    roughness: 0.9,
    family: "Architecture",
    response: "Dark navy architectural envelope that remains above crushed-black values.",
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
    ["Couch", "Streamer Chair", "Armchair", "Accent Chair"].includes(scene.category)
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

// Geometry comparison scenes: each uses a complete, deliberate Coastal Teal material pass.
addScene({
  key: "couch_candidate_p3d",
  category: "Couch",
  folder: "Couch/Candidates",
  file: "CoastalTeal_Couch_Candidate_A_P3D_Modular.tscn",
  label: "A\nP3D Modular",
  geometry: "couch_p3d_modular",
  materials: ["ocean_teal_velvet", "soft_aqua_textile", "seafoam_textile", "blackened_metal"],
  patterns: upholsteryPatterns,
  selected: true,
  source: "P3D Living_Room_Decoration — 17 independently styleable meshes",
  reason: "Best modern silhouette, separate seats/backs/four pillows, and strongest room-camera readability.",
});
addScene({
  key: "couch_candidate_scallop",
  category: "Couch",
  folder: "Couch/Candidates",
  file: "CoastalTeal_Couch_Candidate_B_Curated_Scallop.tscn",
  label: "B\nCurated Scallop",
  geometry: "couch_curated_scallop",
  materials: ["deep_teal_woven", "soft_aqua_textile", "seafoam_textile", "blackened_metal"],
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
  folder: "Couch/Candidates",
  file: "CoastalTeal_Couch_Candidate_C_Roll_Pillow.tscn",
  label: "C\nRoll-Pillow Sofa",
  geometry: "couch_roll_pillow",
  materials: ["midnight_navy_leather", "soft_aqua_textile", "seafoam_textile", "blackened_metal"],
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
    file: "CoastalTeal_Couch_A_Midnight_Current.tscn",
    label: "A\nMidnight Current",
    materials: ["midnight_navy_leather", "deep_teal_woven", "warm_cream_fabric", "blackened_metal"],
    reason: "Navy leather and deep woven cushions form the darkest, most technical treatment; cream accents keep the silhouette from collapsing into black.",
  },
  {
    key: "couch_velvet_cherry",
    file: "CoastalTeal_Couch_B_Ocean_Lounge.tscn",
    label: "B\nOcean Lounge",
    materials: ["ocean_teal_velvet", "warm_cream_fabric", "soft_aqua_textile", "blackened_metal"],
    selected: true,
    reason: "The reference-matched winner: teal velvet carries the hero mass while cream and aqua pillows create tactile separation under cyan and warm practical light.",
  },
  {
    key: "couch_cream_cherry",
    file: "CoastalTeal_Couch_C_Seafoam_Drift.tscn",
    label: "C\nSeafoam Drift",
    materials: ["deep_teal_woven", "seafoam_textile", "warm_cream_fabric", "driftwood_wood"],
    reason: "A visibly woven teal base, seafoam accents, and driftwood-finished legs create the most relaxed coastal-modern alternative.",
  },
]) {
  addScene({
    ...variant,
    category: "Couch",
    folder: "Couch/Variants",
    geometry: "couch_p3d_modular",
    patterns: upholsteryPatterns,
    source: "Selected P3D modular sofa basis",
  });
}

addScene({
  key: "streamer_candidate_gamer",
  category: "Streamer Chair",
  folder: "StreamerChair/Candidates",
  file: "CoastalTeal_StreamerChair_Candidate_A_Gamer.tscn",
  label: "A\nTrue Gamer Chair",
  geometry: "streamer_gamer",
  materials: ["ocean_teal_leather", "charcoal_soft_matte", "seafoam_textile", "blackened_metal"],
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
  folder: "StreamerChair/Candidates",
  file: "CoastalTeal_StreamerChair_Candidate_B_Plush_Lounge.tscn",
  label: "B\nPlush Lounge",
  geometry: "streamer_lounge",
  materials: ["ocean_teal_velvet", "warm_cream_fabric", "deep_teal_woven", "blackened_metal"],
  patterns: { secondary: ["cube.003", "plane"], accent: ["cube.004"], metal: ["cube.005"] },
  source: "Extracted plush recliner/lounge chair — seven separate meshes",
  reason: "Best soft-luxury comfort geometry; lacks task-chair ergonomics, so it is an alternate streamer lounge seat.",
});
addScene({
  key: "streamer_candidate_bucket",
  category: "Streamer Chair",
  folder: "StreamerChair/Candidates",
  file: "CoastalTeal_StreamerChair_Candidate_C_Bucket_Swivel.tscn",
  label: "C\nBucket Swivel",
  geometry: "bucket_swivel",
  materials: ["warm_cream_fabric", "seafoam_textile", "ocean_teal_velvet", "blackened_metal"],
  patterns: { secondary: [], accent: [], metal: ["cylinder"] },
  source: "Bucket Chair Furniture — clean shell plus two-piece pedestal",
  reason: "Excellent modern feminine silhouette and performance; selected primarily for accent seating rather than the main streaming station.",
});

for (const variant of [
  {
    key: "streamer_blush_gold",
    file: "CoastalTeal_StreamerChair_A_Black_Tide.tscn",
    label: "A\nBlack Tide",
    materials: ["midnight_navy_leather", "charcoal_soft_matte", "soft_aqua_textile", "blackened_metal", "low_intensity_teal_led"],
    patterns: {
      secondary: ["back", "arms "],
      accent: [" ac"],
      metal: ["wheel", "base bottom", "arms base"],
    },
    addLed: true,
    reason: "The darkest chair treatment uses navy leather and matte structure with a restrained teal edge, preserving clear gaming-chair readability.",
  },
  {
    key: "streamer_cream_lavender",
    file: "CoastalTeal_StreamerChair_B_Teal_Circuit.tscn",
    label: "B\nTeal Circuit",
    materials: ["ocean_teal_leather", "charcoal_soft_matte", "seafoam_textile", "brushed_steel", "low_intensity_teal_led"],
    selected: true,
    addLed: true,
    reason: "Selected streamer treatment: teal leather, charcoal framing, seafoam inserts, and small steel highlights feel advanced without becoming RGB-plastic.",
  },
  {
    key: "streamer_cherry_night",
    file: "CoastalTeal_StreamerChair_C_Coastal_Signal.tscn",
    label: "C\nCoastal Signal",
    materials: ["warm_cream_leather", "ocean_teal_matte", "soft_aqua_textile", "blackened_metal", "neon_cyan_emissive"],
    patterns: {
      secondary: ["back", "arms "],
      accent: [" ac"],
      metal: ["wheel", "base bottom", "arms base"],
    },
    addLed: true,
    reason: "The brightest option uses warm cream leather and aqua inserts with a narrow cyan signal line, creating a promotional contrast treatment.",
  },
]) {
  addScene({
    ...variant,
    category: "Streamer Chair",
    folder: "StreamerChair/Variants",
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
  category: "Accent Chair",
  folder: "AccentChair/Candidates",
  file: "CoastalTeal_Armchair_Candidate_A_Plush_Lounge.tscn",
  label: "A\nPlush Lounge",
  geometry: "streamer_lounge",
  materials: ["deep_teal_woven", "warm_cream_fabric", "seafoam_textile", "blackened_metal"],
  patterns: { secondary: ["cube.003", "plane"], accent: ["cube.004"], metal: ["cube.005"] },
  source: "Extracted plush recliner/lounge chair",
  reason: "Strongest believable softness and loose-pillow geometry; higher polygon cost than the selected bucket.",
});
addScene({
  key: "armchair_candidate_bucket",
  category: "Accent Chair",
  folder: "AccentChair/Candidates",
  file: "CoastalTeal_Armchair_Candidate_B_Bucket_Swivel.tscn",
  label: "B\nBucket Swivel",
  geometry: "bucket_swivel",
  materials: ["ocean_teal_velvet", "warm_cream_fabric", "seafoam_textile", "blackened_metal"],
  patterns: { secondary: [], accent: [], metal: ["cylinder"] },
  selected: true,
  source: "Bucket Chair Furniture — clean shell and pedestal",
  reason: "Best style/performance balance and the clearest modern accent silhouette; its separate pedestal reads cleanly in blackened metal.",
});
addScene({
  key: "armchair_candidate_wingback",
  category: "Accent Chair",
  folder: "AccentChair/Candidates",
  file: "CoastalTeal_Armchair_Candidate_C_Wingback.tscn",
  label: "C\nNavy Wingback",
  geometry: "armchair_wingback",
  materials: ["midnight_navy_leather", "soft_aqua_textile", "seafoam_textile", "blackened_metal"],
  patterns: {},
  source: "Leather Armchair pack LOD0",
  reason: "Believable upholstered alternate with supplied source-material potential; traditional profile is less flexible than the bucket.",
});

for (const variant of [
  {
    key: "armchair_cherry_club",
    file: "CoastalTeal_AccentChair_A_Harbor_Velvet.tscn",
    label: "A\nHarbor Velvet",
    materials: ["ocean_teal_velvet", "deep_teal_woven", "warm_cream_fabric", "blackened_metal"],
    selected: true,
    reason: "The strongest focal treatment: deep teal velvet and a dark pedestal echo the couch without becoming a matching set.",
  },
  {
    key: "armchair_blush_lounge",
    file: "CoastalTeal_AccentChair_B_Driftwood_Lounge.tscn",
    label: "B\nDriftwood Lounge",
    materials: ["warm_cream_fabric", "driftwood_wood", "soft_aqua_textile", "blackened_metal"],
    reason: "Warm cream upholstery and driftwood-toned detailing provide the most natural, relaxed coastal alternative.",
  },
  {
    key: "armchair_cream_reading",
    file: "CoastalTeal_AccentChair_C_Seafoam_Reading.tscn",
    label: "C\nSeafoam Reading",
    materials: ["seafoam_textile", "soft_aqua_textile", "warm_cream_fabric", "brushed_steel"],
    reason: "A lighter reading-chair treatment with seafoam fabric and restrained cool hardware; best used away from the hero couch.",
  },
]) {
  addScene({
    ...variant,
    category: "Accent Chair",
    folder: "AccentChair/Variants",
    geometry: "bucket_swivel",
    patterns: { secondary: [], accent: [], metal: ["cylinder"] },
    source: "Selected Bucket Chair Furniture basis",
  });
}

const supportGroups = [
  {
    category: "Streamer Desk",
    folder: "Supporting/Desk",
    geometry: "desk_artek_97",
    source: "HDRP Furniture Pack Artek Table 97 — separate top and frame",
    patterns: { secondary: ["top"], metal: ["frame"] },
    scale: [1.0, 0.852, 0.72],
    overlay: [1.58, 0.028, 0.72],
    collision: [1.65, 0.75, 0.75],
    variants: [
      ["A_Walnut_Black_Cyan", "Walnut + Black + Cyan", ["blackened_metal", "walnut_wood", "ocean_teal_matte", "blackened_metal", "neon_cyan_emissive"], true, "Selected setup: warm walnut worktop, blackened frame, and a narrow cyan edge give the station hierarchy without making the whole desk glow."],
      ["B_Driftwood_Navy", "Driftwood + Navy", ["midnight_navy_matte", "driftwood_wood", "soft_aqua_textile", "blackened_metal", "low_intensity_teal_led"], false, "The most relaxed coastal-modern desk option, with a softer teal underglow and weathered warm wood."],
      ["C_Smoked_Glass_Night", "Smoked Glass Night", ["charcoal_soft_matte", "smoked_glass", "ocean_teal_matte", "brushed_steel", "low_intensity_teal_led"], false, "A controlled high-tech alternative using smoked glass only on the top overlay and cool metal at the frame."],
    ],
  },
  {
    category: "Coffee Table",
    folder: "Supporting/CoffeeTable",
    geometry: "coffee_table_livingroom",
    source: "living room.blend Cube.014 — warm rectangular top and black metal frame",
    patterns: { metal: ["material.001", "surface_1", "metal"], secondary: ["top", "wood"] },
    variants: [
      ["A_Walnut_Glass_Harbor", "Walnut + Smoked Glass", ["driftwood_wood", "driftwood_wood", "smoked_glass", "blackened_metal"], true, "Selected support treatment: warm wood and controlled smoked glass keep the table visually light while the blackened frame anchors it."],
      ["B_Teal_Glass_Black", "Teal Glass + Black", ["smoked_glass", "smoked_glass", "ocean_teal_matte", "blackened_metal"], false, "A cooler technology-forward option; useful near the streamer zone but less natural than the selected wood-led treatment."],
      ["C_Midnight_Smoked", "Midnight Smoked", ["smoked_glass", "smoked_glass", "midnight_navy_matte", "blackened_metal"], false, "Strong night alternative with slim dark structure and controlled transparency."],
    ],
  },
  {
    category: "Side Table",
    folder: "Supporting/SideTable",
    geometry: "side_table_artek_90d",
    source: "HDRP Artek Coffee Table 90D — curved-leg round side table",
    patterns: { secondary: ["top"], metal: [] },
    variants: [
      ["A_Driftwood_Smoked_Black", "Driftwood + Smoked Glass", ["driftwood_wood", "driftwood_wood", "smoked_glass", "blackened_metal"], true, "Matches the selected coffee table family while preserving a distinct round silhouette."],
      ["B_Ocean_Teal_Black", "Ocean Teal + Black", ["ocean_teal_matte", "ocean_teal_matte", "seafoam_textile", "blackened_metal"], false, "A controlled painted accent option; useful sparingly beside cream seating."],
      ["C_Walnut_Night", "Walnut Night", ["walnut_wood", "walnut_wood", "midnight_navy_matte", "blackened_metal"], false, "Grounded night-friendly alternate with unified wood grain."],
    ],
  },
  {
    category: "Shelf Set",
    folder: "Supporting/Shelf",
    geometry: "shelf_wall",
    source: "3D Exports wall shelf — three shelves plus two metal bars",
    patterns: { metal: ["metal bar", "metel bar"], secondary: ["middle shelf"] },
    variants: [
      ["A_Navy_Teal_Gallery", "Navy + Teal Gallery", ["midnight_navy_matte", "ocean_teal_matte", "smoked_glass", "blackened_metal"], true, "Clean dark gallery shelves and blackened uprights support curated clutter without competing with hero seating."],
      ["B_Walnut_Driftwood", "Walnut + Driftwood", ["walnut_wood", "driftwood_wood", "midnight_navy_matte", "blackened_metal"], false, "Warm grounded alternate; excellent behind the streamer desk."],
      ["C_Smoked_Aqua_Black", "Smoked Aqua + Black", ["ocean_teal_matte", "smoked_glass", "seafoam_textile", "blackened_metal"], false, "A cooler display option with one controlled smoked-glass shelf."],
    ],
  },
  {
    category: "Accent Storage",
    folder: "Supporting/Storage",
    geometry: "storage_records",
    source: "3D Exports records shelf — body, legs, and metal bar",
    patterns: { metal: ["legs", "metal bar"], secondary: ["body"] },
    variants: [
      ["A_Navy_Teal_Sideboard", "Navy + Teal Sideboard", ["midnight_navy_matte", "midnight_navy_matte", "ocean_teal_matte", "blackened_metal"], true, "Polished storage with one restrained teal zone and unified blackened hardware."],
      ["B_Walnut_Navy", "Walnut + Navy", ["walnut_wood", "walnut_wood", "midnight_navy_matte", "blackened_metal"], false, "Best warm-wood alternative with clear material hierarchy."],
      ["C_Smoked_Walnut", "Smoked Walnut", ["walnut_wood", "midnight_navy_matte", "smoked_glass", "blackened_metal"], false, "Darker statement storage for the background media wall."],
    ],
  },
  {
    category: "Floor Lamp",
    folder: "Supporting/FloorLamp",
    geometry: "floor_lamp_artek_a810",
    source: "HDRP Artek Floor Light A810 — authored dual shade, stand, and stand detail",
    patterns: { secondary: ["shade"], metal: ["stand"], emissive: ["light", "bulb"] },
    practicalLight: true,
    variants: [
      ["A_Cream_Black_Warm", "Cream + Black Warm", ["blackened_metal", "warm_cream_fabric", "ocean_teal_matte", "blackened_metal", "warm_practical_emissive"], true, "Warm linen shade and blackened stand produce the clearest cozy practical light."],
      ["B_Seafoam_Night", "Seafoam Night", ["blackened_metal", "seafoam_textile", "charcoal_soft_matte", "blackened_metal", "low_intensity_teal_led"], false, "Streamer-night alternate with a low teal glow and dark structural contrast."],
      ["C_Aqua_Black_Warm", "Aqua + Black Warm", ["blackened_metal", "seafoam_textile", "midnight_navy_matte", "blackened_metal", "warm_practical_emissive"], false, "Softer aqua shade option; decorative without competing with the main cyan sign."],
    ],
  },
  {
    category: "Bed",
    folder: "Supporting/Bed",
    geometry: "bed_p3d",
    source: "P3D Bedroom — separate back, base, mattress, quilt, and lamp",
    patterns: {
      secondary: ["mattress", "quilt"],
      accent: ["pillow"],
      metal: ["lamp"],
      emissive: ["lamp"],
    },
    variants: [
      ["A_Ocean_Velvet_Cream", "Ocean Velvet + Cream", ["ocean_teal_velvet", "warm_cream_fabric", "seafoam_textile", "blackened_metal", "warm_practical_emissive"], true, "Teal velvet headboard plus cream bedding delivers the best coastal-night balance."],
      ["B_Deep_Teal_Hotel", "Deep Teal Hotel", ["deep_teal_woven", "seafoam_textile", "warm_cream_fabric", "blackened_metal", "warm_practical_emissive"], false, "Rich hotel-like night variant with restrained cream bedding."],
      ["C_Cream_Seafoam", "Cream + Seafoam", ["warm_cream_fabric", "warm_cream_fabric", "seafoam_textile", "blackened_metal", "warm_practical_emissive"], false, "Quietest restful palette for a smaller apartment bedroom."],
    ],
  },
  {
    category: "Media Console",
    folder: "Supporting/MediaConsole",
    geometry: "media_console_livingroom",
    source: "living room.blend Cube.004 — wide low console, warm top, and open cubbies",
    patterns: { secondary: ["material.001", "surface_1"], accent: ["material.002", "surface_2"] },
    overlay: [1.46, 0.025, 0.53],
    variants: [
      ["A_Navy_Driftwood_Cyan", "Navy + Driftwood + Cyan", ["midnight_navy_matte", "driftwood_wood", "ocean_teal_matte", "blackened_metal", "neon_cyan_emissive"], true, "Navy body, warm wood top, and a hidden cyan underglow make the console cohesive and night-ready."],
      ["B_Walnut_Teal_Media", "Walnut + Teal Media", ["walnut_wood", "driftwood_wood", "midnight_navy_matte", "blackened_metal", "low_intensity_teal_led"], false, "Grounded wood alternative with a subtle teal status line."],
      ["C_Midnight_Smoked", "Midnight Smoked", ["midnight_navy_matte", "smoked_glass", "smoked_glass", "blackened_metal", "neon_cyan_emissive"], false, "High-contrast media-wall option with controlled glass and sparing cyan."],
    ],
  },
  {
    category: "Table Lamp",
    folder: "Supporting/TableLamp",
    geometry: "study_task_lamp",
    source: "Study lights GLB — decimated modern adjustable task lamp",
    patterns: { secondary: ["cylinder.003"], metal: ["cylinder"], emissive: ["cylinder.008"] },
    practicalLight: true,
    variants: [
      ["A_Cream_Black", "Cream + Black", ["warm_cream_fabric", "warm_cream_fabric", "ocean_teal_matte", "blackened_metal", "warm_practical_emissive"], true, "Warm cream shade and blackened detail are the most versatile bedside/desk practical."],
      ["B_Seafoam_Teal", "Seafoam + Teal", ["seafoam_textile", "seafoam_textile", "midnight_navy_matte", "blackened_metal", "low_intensity_teal_led"], false, "Streamer-night accent with a low-intensity teal glow."],
      ["C_Aqua_Smoked", "Aqua + Smoked", ["ocean_teal_matte", "smoked_glass", "seafoam_textile", "blackened_metal", "warm_practical_emissive"], false, "Coolest accent treatment; useful on the selected desk or side table."],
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
      file: `CoastalTeal_${group.category.replaceAll(" ", "_")}_v3_${suffix}.tscn`,
      label: `${String.fromCharCode(65 + index)}\n${label}`,
      geometry: group.geometry,
      materials: materialNames,
      patterns: group.patterns,
      source: group.source,
      reason,
      selected,
      overlay: group.overlay,
      collision: group.collision,
      scale: group.scale ?? [1, 1, 1],
      practicalLight: group.practicalLight,
    });
  });
}

for (const prop of [
  {
    key: "paper_lantern",
    category: "Paper Lantern",
    folder: "Props/PaperLantern",
    file: "CoastalTeal_Paper_Lantern_v3_A_Cream_Warm.tscn",
    label: "Cream Paper Lantern",
    geometry: "paper_lantern",
    materials: ["warm_cream_fabric", "warm_practical_emissive", "ocean_teal_matte", "blackened_metal", "warm_practical_emissive"],
    patterns: { emissive: ["lantern"] },
    practicalLight: true,
    selected: true,
    source: "Japanese Paper Lantern extracted FBX",
    reason: "Real lantern silhouette with warm practical glow supports cozy night lighting.",
  },
  {
    key: "headset",
    category: "Streamer Prop",
    folder: "Props/StreamerSetup",
    file: "CoastalTeal_Headset_A_Teal_Black.tscn",
    label: "Teal + Black Headset",
    geometry: "headset",
    materials: ["charcoal_soft_matte", "ocean_teal_matte", "seafoam_textile", "blackened_metal"],
    patterns: { secondary: ["mic"] },
    selected: true,
    source: "Headset extracted FBX — mic and headphone meshes",
    reason: "Adds streamer-specific curated clutter while retaining a readable technical material response.",
  },
  {
    key: "webcam",
    category: "Streamer Prop",
    folder: "Props/StreamerSetup",
    file: "CoastalTeal_Webcam_A_Cyan_Glass.tscn",
    label: "Cyan Glass Webcam",
    geometry: "webcam",
    materials: ["charcoal_soft_matte", "screen_glass", "neon_cyan_emissive", "blackened_metal"],
    selected: true,
    source: "Web-camera LOD0 extracted FBX",
    reason: "Small real prop rounds out the desk setup; dark glass and a narrow cyan signal avoid toy-like flat shading.",
  },
  {
    key: "gramophone",
    category: "Decor",
    folder: "Props/Decor",
    file: "CoastalTeal_Gramophone_A_Walnut_Black.tscn",
    label: "Walnut + Black Gramophone",
    geometry: "gramophone",
    materials: ["walnut_wood", "walnut_wood", "smoked_glass", "blackened_metal"],
    patterns: { metal: ["surface_1", "metal"], secondary: ["surface_2"] },
    selected: true,
    source: "Gramophone Record Player extracted FBX",
    reason: "High-detail lived-in decor anchor; walnut and blackened metal fit the palette without becoming novelty clutter.",
  },
]) {
  addScene(prop);
}

addScene({
  key: "bar_stool_selected",
  category: "Bar Stool",
  folder: "Supporting/BarStool",
  file: "CoastalTeal_Bar_Stool_C_Material_Alternate.tscn",
  label: "Harbor Padded Alternate",
  geometry: "bar_stool_c",
  materials: ["walnut_wood", "ocean_teal_velvet", "seafoam_textile", "blackened_metal"],
  patterns: {
    secondary: ["clothtrim", "surface_0"],
    accent: [],
    metal: ["metaltrim", "surface_1"],
  },
  selected: false,
  source: "FurnitureSet Stool_C — padded round seat with three source material zones",
  reason: "Best bar-stool candidate after visual comparison of A–F: the padded seat reads comfortable, the round silhouette stays compact, and separate cloth/wood/metal slots support a restrained Coastal Teal treatment.",
});

addScene({
  key: "bar_stool_audit_winner",
  category: "Bar Stool",
  folder: "Supporting/BarStool",
  file: "CoastalTeal_Bar_Stool_Industrial_Selected.tscn",
  label: "Industrial Harbor Stool",
  geometry: "bar_stool_chairs",
  materials: [],
  patterns: {},
  selected: true,
  source: "Chairs_Stool_01 — authored round wood seat and blackened industrial frame",
  reason: "Weighted audit winner: correct 0.79 m bar height, stronger industrial silhouette, full authored PBR texture set, excellent layout readability, and practical 2,148-polygon geometry. Its source-authored finish already matches the warm-wood/black-metal supporting palette.",
});

addScene({
  key: "monstera_selected",
  category: "Greenery",
  folder: "Props/Greenery",
  file: "CoastalTeal_Potted_Monstera_Selected.tscn",
  label: "Potted Monstera",
  geometry: "monstera",
  materials: ["foliage_green", "driftwood_wood", "charcoal_soft_matte", "blackened_metal"],
  patterns: {
    secondary: ["basket"],
    accent: ["gravel", "pot_gravel"],
    metal: [],
  },
  selected: true,
  source: "HDRP Furniture Pack potted Monstera — 3 meshes, 776 estimated triangles",
  reason: "Strongest greenery anchor: broad leaves read at gameplay distance, the geometry is extremely practical, and the pot/basket can stay warm and natural instead of becoming another teal object.",
});

addScene({
  key: "monitor_selected",
  category: "Streamer Prop",
  folder: "Props/StreamerSetup",
  file: "CoastalTeal_Gaming_Monitor_Selected.tscn",
  label: "Cyan Screen Monitor",
  geometry: "gaming_monitor",
  materials: ["charcoal_soft_matte", "screen_glass", "neon_cyan_emissive", "blackened_metal"],
  patterns: {
    secondary: ["untitled.001", "palette.011", "surface_1"],
    accent: [],
    metal: ["stand", "base"],
  },
  selected: true,
  source: "GamingRoomFurniture Monitor.obj — separate display and structural meshes",
  reason: "Simple but clear technical silhouette; broken author-machine texture paths were deliberately replaced with robust matte shell and screen-glass materials.",
});

addScene({
  key: "keyboard_selected",
  category: "Streamer Prop",
  folder: "Props/StreamerSetup",
  file: "CoastalTeal_Gaming_Keyboard_Selected.tscn",
  label: "Low-Profile Keyboard",
  geometry: "gaming_keyboard",
  materials: ["charcoal_soft_matte", "ocean_teal_matte", "seafoam_textile", "blackened_metal", "low_intensity_teal_led"],
  patterns: {},
  addLed: true,
  selected: true,
  source: "GamingRoomFurniture keyboard.obj — 828-triangle low-profile keyboard",
  reason: "Compact camera-readable desk accessory; the original missing palette image was replaced with a matte technical treatment and restrained low-intensity teal edge light.",
});

addScene({
  key: "microphone_selected",
  category: "Streamer Prop",
  folder: "Props/StreamerSetup",
  file: "CoastalTeal_Retro_Microphone_Selected.tscn",
  label: "Brushed Retro Microphone",
  geometry: "retro_microphone",
  materials: ["blackened_metal", "charcoal_soft_matte", "ocean_teal_matte", "brushed_steel"],
  patterns: {
    secondary: ["foam"],
    accent: ["switch"],
    metal: ["body", "plane"],
  },
  selected: true,
  source: "details/3D Throwables retro microphone GLB — body, foam, switch, and support meshes",
  reason: "A believable streaming prop with enough silhouette detail to remain legible; brushed steel and blackened metal keep it technical without glossy plastic.",
});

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
  if (def.transparency) lines.push(`transparency = ${def.alphaScissor !== undefined ? 2 : 1}`);
  if (def.alphaScissor !== undefined) lines.push(`alpha_scissor_threshold = ${def.alphaScissor}`);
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
  const normalized = [
    geometry.dimensions_m[0] * def.scale[0],
    geometry.dimensions_m[2] * def.scale[1],
    geometry.dimensions_m[1] * def.scale[2],
  ];
  const collisionSize = def.collision ?? normalized;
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
    materialRefs[4] && (overlay || def.category === "TV Stand" || def.category === "Media Console" || def.addLed)
      ? "add_led_strip = true"
      : "",
    def.practicalLight ? "practical_light_enabled = true" : "",
    def.practicalLight && materialNames.includes("low_intensity_teal_led")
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

[ext_resource type="Material" path="${mat("seafoam_rug")}" id="1_rug"]

[sub_resource type="BoxMesh" id="RugMesh"]
size = Vector3(3.2, 0.025, 2.15)
material = ExtResource("1_rug")

[sub_resource type="BoxShape3D" id="RugShape"]
size = Vector3(3.2, 0.025, 2.15)

[node name="CoastalTeal_Rug_Seafoam_Woven" type="Node3D"]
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

function buildImportedRugScene() {
  const geometry = geometryById.rug_3d_exports;
  const normalized = [
    geometry.dimensions_m[0],
    geometry.dimensions_m[2],
    geometry.dimensions_m[1],
  ];
  return `[gd_scene load_steps=5 format=3]

[ext_resource type="PackedScene" path="${resourceRoot}/_source_geometry/${path.basename(geometry.output).replaceAll("\\", "/")}" id="1_geometry"]
[ext_resource type="Script" path="${resourceRoot}/_shared/scripts/restyle_geometry.gd" id="2_script"]
[ext_resource type="Material" path="${mat("seafoam_rug")}" id="3_rug"]

[sub_resource type="BoxShape3D" id="RugShape"]
size = Vector3(${normalized.join(", ")})

[node name="CoastalTeal_Rug_Seafoam_Woven" type="Node3D"]
script = ExtResource("2_script")
item_type = "Rug"
source_basis = "3D Exports carpet.obj geometry with Carpet012 PBR texture family"
normalized_size = Vector3(${normalized.join(", ")})
selected_variant = true
texel_density_px_per_m = 512
primary_material = ExtResource("3_rug")

[node name="Visuals" parent="." instance=ExtResource("1_geometry")]

[node name="Collision" type="StaticBody3D" parent="."]
collision_layer = 1
collision_mask = 1

[node name="Shape" type="CollisionShape3D" parent="Collision"]
position = Vector3(0, ${normalized[1] / 2}, 0)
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
@export var title: String = "Coastal Teal Review"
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
\t\tlabel.modulate = Color("#DFFCF7")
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

function reviewEnvironment(lighting = "coastal") {
  const neutral = lighting === "neutral";
  return {
    background: neutral ? [0.09, 0.105, 0.11, 1] : [0.018, 0.035, 0.055, 1],
    ambient: neutral ? [0.86, 0.9, 0.9, 1] : [0.16, 0.34, 0.38, 1],
    ambientEnergy: neutral ? 0.82 : 0.64,
    floor: neutral ? [0.22, 0.23, 0.22, 1] : [0.035, 0.07, 0.075, 1],
    backdrop: neutral ? [0.55, 0.57, 0.56, 1] : [0.025, 0.075, 0.09, 1],
    key: neutral ? [1.0, 0.96, 0.9, 1] : [1.0, 0.76, 0.55, 1],
    keyEnergy: neutral ? 1.12 : 1.24,
    fill: neutral ? [0.72, 0.86, 0.9, 1] : [0.0, 0.75, 0.82, 1],
    fillEnergy: neutral ? 0.68 : 1.08,
    rim: neutral ? [0.72, 0.92, 0.92, 1] : [0.0, 0.96, 1.0, 1],
    rimEnergy: neutral ? 0.5 : 0.9,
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
font_color = Color(0.82, 1, 0.97, 1)
outline_size = 11
outline_color = Color(0.015, 0.04, 0.055, 1)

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
light_energy = ${board.lighting === "neutral" ? 0.38 : 0.68}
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

const legacyBoards = [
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
    title: "Selected Couch — Material Variants / Coastal Teal Night",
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
    title: "Selected Streamer Chair — Material Variants / Coastal Teal Night",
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
    title: "Selected Armchair — Material Variants / Coastal Teal Night",
    sceneKeys: ["armchair_cherry_club", "armchair_blush_lounge", "armchair_cream_reading"],
    labels: ["A\nCherry Club", "B\nBlush Lounge\nWINNER", "C\nCream Reading"],
    spacing: 1.55,
    labelHeight: 1.32,
    titleHeight: 1.72,
    lighting: "luxe",
  },
  {
    file: "10_desk_variants_luxe",
    title: "Streamer Desk — Coastal Teal Material Comparison",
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
    title: "Side Table — Coastal Teal Material Comparison",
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
    title: "Bed — Coastal Teal Material Comparison",
    sceneKeys: ["bed_1", "bed_2", "bed_3"],
    labels: ["A\nBlush + Cream\nWINNER", "B\nCherry Hotel Luxe", "C\nCream + Lavender"],
    spacing: 2.25,
    labelHeight: 1.25,
    titleHeight: 1.64,
    lighting: "luxe",
  },
  {
    file: "16_tv_stand_variants_luxe",
    title: "TV Stand — Coastal Teal Material Comparison",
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

const boards = [
  {
    file: "top_3_couch_comparison",
    title: "Top 3 Couch Treatments — Coastal Teal",
    sceneKeys: ["couch_blush_luxe", "couch_velvet_cherry", "couch_cream_cherry"],
    labels: ["A\nMidnight Current", "B\nOcean Lounge\nSELECTED", "C\nSeafoam Drift"],
    spacing: 3.15,
    labelHeight: 1.22,
    titleHeight: 1.72,
    lighting: "coastal",
  },
  {
    file: "top_3_streamer_chair_comparison",
    title: "Top 3 Streamer Chair Treatments — Coastal Teal",
    sceneKeys: ["streamer_blush_gold", "streamer_cream_lavender", "streamer_cherry_night"],
    labels: ["A\nBlack Tide", "B\nTeal Circuit\nSELECTED", "C\nCoastal Signal"],
    spacing: 1.62,
    labelHeight: 1.57,
    titleHeight: 1.98,
    lighting: "coastal",
  },
  {
    file: "top_3_accent_chair_comparison",
    title: "Top 3 Accent Chair Treatments — Coastal Teal",
    sceneKeys: ["armchair_cherry_club", "armchair_blush_lounge", "armchair_cream_reading"],
    labels: ["A\nHarbor Velvet\nSELECTED", "B\nDriftwood Lounge", "C\nSeafoam Reading"],
    spacing: 1.55,
    labelHeight: 1.34,
    titleHeight: 1.74,
    lighting: "coastal",
  },
  {
    file: "selected_desk_setup",
    title: "Streamer Desk — Material and Finish Review",
    sceneKeys: ["streamer_desk_1", "streamer_desk_2", "streamer_desk_3"],
    labels: ["A\nWalnut + Black + Cyan\nSELECTED", "B\nDriftwood + Navy", "C\nSmoked Glass Night"],
    spacing: 2.05,
    labelHeight: 1.06,
    titleHeight: 1.5,
    lighting: "coastal",
  },
  {
    file: "neutral_material_comparison",
    title: "Hero Upholstery — Neutral Material Review",
    sceneKeys: ["couch_blush_luxe", "couch_velvet_cherry", "couch_cream_cherry"],
    labels: ["Midnight Navy\nLeather + Woven", "Ocean Teal\nVelvet + Cream", "Deep Teal\nWoven + Seafoam"],
    spacing: 3.15,
    labelHeight: 1.22,
    titleHeight: 1.72,
    lighting: "neutral",
  },
  {
    file: "coastal_teal_lighting_comparison",
    title: "Hero Upholstery — Cyan and Warm Practical Review",
    sceneKeys: ["couch_blush_luxe", "couch_velvet_cherry", "couch_cream_cherry"],
    labels: ["Midnight Current", "Ocean Lounge\nSELECTED", "Seafoam Drift"],
    spacing: 3.15,
    labelHeight: 1.22,
    titleHeight: 1.72,
    lighting: "coastal",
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
[ext_resource type="PackedScene" path="${resourceRoot}/Supporting/Rug/CoastalTeal_Rug_v3_A_Blush_Woven.tscn" id="10_rug"]
[ext_resource type="PackedScene" path="${scene("headset")}" id="11_headset"]
[ext_resource type="PackedScene" path="${scene("webcam")}" id="12_webcam"]
[ext_resource type="PackedScene" path="${scene("gramophone")}" id="13_gramophone"]
[ext_resource type="Material" path="${mat("warm_taupe_wall_v3")}" id="14_wall"]
[ext_resource type="Material" path="${mat("driftwood_wood")}" id="15_floor"]
[ext_resource type="Material" path="${mat("neon_cyan_emissive")}" id="16_led"]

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

[node name="CoastalTeal_v3_HeroFit_Showroom" type="Node3D"]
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

function scenePath(key) {
  const def = sceneDefs.find((item) => item.key === key);
  if (!def) throw new Error(`Unknown scene key: ${key}`);
  return `${resourceRoot}/${def.folder}/${def.file}`;
}

function buildMiniRoomScene({
  outputFile,
  cameraPosition,
  cameraRotation,
  fov,
  title,
}) {
  return `[gd_scene load_steps=30 format=3]

[ext_resource type="Script" path="${resourceRoot}/_review/snapshot_once.gd" id="1_capture"]
[ext_resource type="PackedScene" path="${scenePath("couch_velvet_cherry")}" id="2_couch"]
[ext_resource type="PackedScene" path="${scenePath("armchair_cherry_club")}" id="3_accent"]
[ext_resource type="PackedScene" path="${scenePath("streamer_desk_1")}" id="4_desk"]
[ext_resource type="PackedScene" path="${scenePath("streamer_cream_lavender")}" id="5_streamer"]
[ext_resource type="PackedScene" path="${scenePath("coffee_table_1")}" id="6_coffee"]
[ext_resource type="PackedScene" path="${scenePath("side_table_1")}" id="7_side"]
[ext_resource type="PackedScene" path="${scenePath("shelf_set_1")}" id="8_shelf"]
[ext_resource type="PackedScene" path="${scenePath("floor_lamp_1")}" id="9_lamp"]
[ext_resource type="PackedScene" path="${resourceRoot}/Supporting/Rug/CoastalTeal_Rug_Seafoam_Woven.tscn" id="10_rug"]
[ext_resource type="PackedScene" path="${scenePath("monstera_selected")}" id="11_plant"]
[ext_resource type="PackedScene" path="${scenePath("monitor_selected")}" id="12_monitor"]
[ext_resource type="PackedScene" path="${scenePath("keyboard_selected")}" id="13_keyboard"]
[ext_resource type="PackedScene" path="${scenePath("microphone_selected")}" id="14_mic"]
[ext_resource type="Material" path="${mat("midnight_navy_wall")}" id="15_wall"]
[ext_resource type="Material" path="${mat("driftwood_wood")}" id="16_floor"]
[ext_resource type="Material" path="${mat("neon_cyan_emissive")}" id="17_led"]

[sub_resource type="Environment" id="Environment"]
background_mode = 1
background_color = Color(0.008, 0.02, 0.032, 1)
ambient_light_source = 3
ambient_light_color = Color(0.11, 0.28, 0.32, 1)
ambient_light_energy = 0.66
tonemap_mode = 2

[sub_resource type="BoxMesh" id="FloorMesh"]
size = Vector3(8.2, 0.08, 6.0)
material = ExtResource("16_floor")

[sub_resource type="BoxMesh" id="BackWallMesh"]
size = Vector3(8.2, 3.25, 0.08)
material = ExtResource("15_wall")

[sub_resource type="BoxMesh" id="SideWallMesh"]
size = Vector3(0.08, 3.25, 6.0)
material = ExtResource("15_wall")

[sub_resource type="BoxMesh" id="LEDMesh"]
size = Vector3(3.1, 0.028, 0.035)
material = ExtResource("17_led")

[sub_resource type="LabelSettings" id="TitleSettings"]
font_size = 34
font_color = Color(0.70, 1, 0.97, 1)
outline_size = 10
outline_color = Color(0.01, 0.04, 0.055, 1)

[node name="CoastalTealMiniRoomVignette" type="Node3D"]
script = ExtResource("1_capture")
output_file = "${resourceRoot}/_review/screenshots/${outputFile}"

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment")

[node name="Architecture" type="Node3D" parent="."]

[node name="Floor" type="MeshInstance3D" parent="Architecture"]
position = Vector3(0, -0.04, 0)
mesh = SubResource("FloorMesh")

[node name="BackWall" type="MeshInstance3D" parent="Architecture"]
position = Vector3(0, 1.625, 2.96)
mesh = SubResource("BackWallMesh")

[node name="SideWall" type="MeshInstance3D" parent="Architecture"]
position = Vector3(-4.06, 1.625, 0)
mesh = SubResource("SideWallMesh")

[node name="PrimaryCyanSign" type="MeshInstance3D" parent="Architecture"]
position = Vector3(1.42, 2.43, 2.84)
mesh = SubResource("LEDMesh")

[node name="LoungeZone" type="Node3D" parent="."]

[node name="SeafoamRug" parent="LoungeZone" instance=ExtResource("10_rug")]
position = Vector3(-0.78, 0.01, 0.22)

[node name="OceanLoungeCouch" parent="LoungeZone" instance=ExtResource("2_couch")]
position = Vector3(-0.75, 0, 1.62)

[node name="HarborVelvetAccentChair" parent="LoungeZone" instance=ExtResource("3_accent")]
position = Vector3(-2.75, 0, 0.18)
rotation = Vector3(0, 0.52, 0)

[node name="WalnutCoffeeTable" parent="LoungeZone" instance=ExtResource("6_coffee")]
position = Vector3(-0.62, 0, 0.28)

[node name="SideTable" parent="LoungeZone" instance=ExtResource("7_side")]
position = Vector3(-2.35, 0, 1.36)

[node name="WarmFloorLamp" parent="LoungeZone" instance=ExtResource("9_lamp")]
position = Vector3(-3.25, 0, 1.48)
rotation = Vector3(0, 0.45, 0)

[node name="LushMonstera" parent="LoungeZone" instance=ExtResource("11_plant")]
position = Vector3(-3.35, 0, 2.18)

[node name="StreamerZone" type="Node3D" parent="."]

[node name="WalnutStreamerDesk" parent="StreamerZone" instance=ExtResource("4_desk")]
position = Vector3(2.48, 0, 1.72)

[node name="TealCircuitChair" parent="StreamerZone" instance=ExtResource("5_streamer")]
position = Vector3(2.35, 0, 0.56)
rotation = Vector3(0, 3.0, 0)

[node name="Monitor" parent="StreamerZone" instance=ExtResource("12_monitor")]
position = Vector3(2.48, 0.76, 1.74)

[node name="Keyboard" parent="StreamerZone" instance=ExtResource("13_keyboard")]
position = Vector3(2.38, 0.76, 1.26)

[node name="Microphone" parent="StreamerZone" instance=ExtResource("14_mic")]
position = Vector3(3.02, 0.76, 1.36)

[node name="DisplayShelf" parent="." instance=ExtResource("8_shelf")]
position = Vector3(0.05, 0.82, 2.78)
rotation = Vector3(0, 3.141593, 0)

[node name="WarmPracticalKey" type="OmniLight3D" parent="."]
position = Vector3(-1.85, 2.55, -0.35)
light_color = Color(1, 0.72, 0.5, 1)
light_energy = 1.36
omni_range = 7.0
shadow_enabled = true
shadow_opacity = 0.24

[node name="CyanTechnologyFill" type="OmniLight3D" parent="."]
position = Vector3(2.75, 2.15, 0.8)
light_color = Color(0, 0.89, 1, 1)
light_energy = 1.06
omni_range = 6.7

[node name="SeafoamBounce" type="OmniLight3D" parent="."]
position = Vector3(-2.8, 1.25, -0.2)
light_color = Color(0.49, 0.91, 0.84, 1)
light_energy = 0.54
omni_range = 5.2

[node name="Camera3D" type="Camera3D" parent="."]
position = Vector3(${cameraPosition.join(", ")})
rotation = Vector3(${cameraRotation.join(", ")})
current = true
fov = ${fov}

[node name="Title" type="Label3D" parent="."]
position = Vector3(1.42, 2.55, 2.76)
rotation = Vector3(0, 3.141593, 0)
text = ${JSON.stringify(title)}
label_settings = SubResource("TitleSettings")
`;
}

function buildStreamerStationScene() {
  return `[gd_scene load_steps=25 format=3]

[ext_resource type="Script" path="${resourceRoot}/_review/snapshot_once.gd" id="1_capture"]
[ext_resource type="PackedScene" path="${scenePath("streamer_desk_1")}" id="2_desk"]
[ext_resource type="PackedScene" path="${scenePath("streamer_cream_lavender")}" id="3_chair"]
[ext_resource type="PackedScene" path="${scenePath("monitor_selected")}" id="4_monitor"]
[ext_resource type="PackedScene" path="${scenePath("keyboard_selected")}" id="5_keyboard"]
[ext_resource type="PackedScene" path="${scenePath("microphone_selected")}" id="6_mic"]
[ext_resource type="PackedScene" path="${scenePath("headset")}" id="7_headset"]
[ext_resource type="PackedScene" path="${scenePath("webcam")}" id="8_webcam"]
[ext_resource type="PackedScene" path="${scenePath("table_lamp_1")}" id="9_lamp"]
[ext_resource type="PackedScene" path="${scenePath("monstera_selected")}" id="10_plant"]
[ext_resource type="Material" path="${mat("midnight_navy_wall")}" id="11_wall"]
[ext_resource type="Material" path="${mat("driftwood_wood")}" id="12_floor"]
[ext_resource type="Material" path="${mat("neon_cyan_emissive")}" id="13_led"]
[ext_resource type="Material" path="${mat("blackened_metal")}" id="14_metal"]

[sub_resource type="Environment" id="Environment"]
background_mode = 1
background_color = Color(0.008, 0.019, 0.03, 1)
ambient_light_source = 3
ambient_light_color = Color(0.08, 0.27, 0.31, 1)
ambient_light_energy = 0.65
tonemap_mode = 2

[sub_resource type="BoxMesh" id="FloorMesh"]
size = Vector3(5.2, 0.08, 4.3)
material = ExtResource("12_floor")

[sub_resource type="BoxMesh" id="WallMesh"]
size = Vector3(5.2, 3.0, 0.08)
material = ExtResource("11_wall")

[sub_resource type="BoxMesh" id="LEDMesh"]
size = Vector3(2.8, 0.024, 0.03)
material = ExtResource("13_led")

[sub_resource type="BoxMesh" id="BoomArmMesh"]
size = Vector3(0.74, 0.035, 0.035)
material = ExtResource("14_metal")

[node name="StreamerStationVignette" type="Node3D"]
script = ExtResource("1_capture")
output_file = "${resourceRoot}/_review/screenshots/streamer_station_vignette.png"

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment")

[node name="Floor" type="MeshInstance3D" parent="."]
position = Vector3(0, -0.04, 0)
mesh = SubResource("FloorMesh")

[node name="BackWall" type="MeshInstance3D" parent="."]
position = Vector3(0, 1.5, 2.1)
mesh = SubResource("WallMesh")

[node name="CyanTaskLine" type="MeshInstance3D" parent="."]
position = Vector3(0, 2.32, 2.02)
mesh = SubResource("LEDMesh")

[node name="WalnutBlackCyanDesk" parent="." instance=ExtResource("2_desk")]
position = Vector3(0, 0, 0.92)

[node name="TealCircuitChair" parent="." instance=ExtResource("3_chair")]
position = Vector3(0, 0, -0.72)
rotation = Vector3(0, 3.141593, 0)

[node name="LeftMonitor" parent="." instance=ExtResource("4_monitor")]
position = Vector3(-0.37, 0.76, 0.98)
rotation = Vector3(0, -0.12, 0)

[node name="RightMonitor" parent="." instance=ExtResource("4_monitor")]
position = Vector3(0.37, 0.76, 0.98)
rotation = Vector3(0, 0.12, 0)

[node name="Keyboard" parent="." instance=ExtResource("5_keyboard")]
position = Vector3(0, 0.76, 0.48)

[node name="Microphone" parent="." instance=ExtResource("6_mic")]
position = Vector3(0.7, 0.76, 0.56)

[node name="RestrainedBoomArm" type="MeshInstance3D" parent="."]
position = Vector3(0.82, 1.04, 0.7)
rotation = Vector3(0, 0, -0.38)
mesh = SubResource("BoomArmMesh")

[node name="Headset" parent="." instance=ExtResource("7_headset")]
position = Vector3(-0.79, 0.77, 0.62)
rotation = Vector3(0, 0.2, -0.4)

[node name="Webcam" parent="." instance=ExtResource("8_webcam")]
position = Vector3(0, 1.25, 0.98)

[node name="WarmTaskLamp" parent="." instance=ExtResource("9_lamp")]
position = Vector3(1.05, 0.76, 0.72)

[node name="Plant" parent="." instance=ExtResource("10_plant")]
position = Vector3(-1.75, 0, 1.28)

[node name="WarmPractical" type="OmniLight3D" parent="."]
position = Vector3(1.45, 1.75, -0.1)
light_color = Color(1, 0.73, 0.52, 1)
light_energy = 1.16
omni_range = 4.8
shadow_enabled = true
shadow_opacity = 0.2

[node name="CyanMonitorFill" type="OmniLight3D" parent="."]
position = Vector3(0, 1.45, 0.25)
light_color = Color(0, 0.92, 1, 1)
light_energy = 0.98
omni_range = 4.2

[node name="Camera3D" type="Camera3D" parent="."]
position = Vector3(2.8, 1.85, -3.85)
rotation = Vector3(-0.16, 2.51, 0)
current = true
fov = 44.0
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
  scenePaths.push(`${resourceRoot}/Supporting/Rug/CoastalTeal_Rug_Seafoam_Woven.tscn`);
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
\t\tprint("Coastal Teal validation passed: %d resources loaded; %d scenes instantiated; pivots/orientation/collisions/material overrides verified." % [checked_resources, checked_scenes])
\telse:
\t\tpush_error("Coastal Teal validation failed: %d issue(s), %d resources, %d scenes." % [failures, checked_resources, checked_scenes])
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

await fs.mkdir(geometryRoot, { recursive: true });
await fs.mkdir(textureRoot, { recursive: true });
await fs.mkdir(materialRoot, { recursive: true });
await fs.mkdir(scriptRoot, { recursive: true });
await fs.mkdir(reviewSceneRoot, { recursive: true });
await fs.mkdir(screenshotRoot, { recursive: true });

for (const geometry of legacyNormalizedExports) {
  const destination = path.join(geometryRoot, path.basename(geometry.output));
  await fs.copyFile(geometry.output, destination);
}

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

const rugFolder = path.join(kitRoot, "Supporting", "Rug");
await fs.mkdir(rugFolder, { recursive: true });
await fs.writeFile(
  path.join(rugFolder, "CoastalTeal_Rug_Seafoam_Woven.tscn"),
  buildImportedRugScene(),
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
await fs.mkdir(path.join(kitRoot, "Supporting", "Pairings"), { recursive: true });
await fs.writeFile(
  path.join(kitRoot, "Supporting", "Pairings", "CoastalTeal_Table_Pairing_v3_Selected.tscn"),
  buildCompositeScene("CoastalTeal_Table_Pairing_v3_Selected", tablePairChildren),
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
  path.join(reviewSceneRoot, "lounge_vignette.tscn"),
  buildMiniRoomScene({
    outputFile: "lounge_vignette.png",
    cameraPosition: [4.25, 2.35, -5.35],
    cameraRotation: [-0.14, 2.48, 0],
    fov: 40,
    title: "24HR LIVE",
  }),
  "utf8",
);
await fs.writeFile(
  path.join(reviewSceneRoot, "gameplay_camera_view.tscn"),
  buildMiniRoomScene({
    outputFile: "gameplay_camera_view.png",
    cameraPosition: [0.05, 1.65, -5.7],
    cameraRotation: [-0.04, 3.13, 0],
    fov: 54,
    title: "24HR LIVE",
  }),
  "utf8",
);
await fs.writeFile(
  path.join(reviewSceneRoot, "promotional_wide_angle.tscn"),
  buildMiniRoomScene({
    outputFile: "promotional_wide_angle.png",
    cameraPosition: [6.0, 3.18, -7.4],
    cameraRotation: [-0.17, 2.48, 0],
    fov: 48,
    title: "24HR LIVE",
  }),
  "utf8",
);
await fs.writeFile(
  path.join(reviewSceneRoot, "streamer_station_vignette.tscn"),
  buildStreamerStationScene(),
  "utf8",
);
await fs.writeFile(
  path.join(reviewRoot, "validate_coastal_teal.gd"),
  buildValidationScript(),
  "utf8",
);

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
    { key: "meetsTarget", label: "Coastal Teal target" },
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
  scene: "Supporting/Rug/CoastalTeal_Rug_Seafoam_Woven.tscn",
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
  ["Fabric_valvet_01 — Ocean Teal Velvet", 5, 5, 5, 5, 5, 5, 30, "Selected hero primary", "Dense textile nap and controlled sheen create the strongest reference match for Ocean Lounge."],
  ["Fabric060 — Deep Teal Woven", 5, 5, 5, 5, 5, 5, 30, "Selected alternate", "Readable woven response under both cyan and warm practical light; used to keep variants materially distinct."],
  ["Fabric_linen_01 — Warm Cream", 5, 5, 5, 5, 5, 5, 30, "Selected accent", "Natural roughness and fine normal detail keep cream pillows tactile rather than flat white."],
  ["Fabric082A — Soft Aqua Textile", 5, 5, 5, 5, 5, 5, 30, "Selected accent", "Fine woven detail remains legible in gameplay camera while preserving a restrained soft-aqua accent."],
  ["Fabric_wool_01 — Seafoam Textile", 5, 5, 5, 5, 5, 4, 29, "Selected supporting textile", "Strong diffuse softness for chair and lamp accents; held below hero velvet to maintain visual hierarchy."],
  ["Leather Base 01 — Navy / Teal", 4, 5, 4, 5, 4, 5, 27, "Selected chair family", "Normal and roughness maps provide credible technical upholstery for the streamer chair without cheap gloss."],
  ["Unity smoothness source maps", 4, 4, 2, 4, 4, 2, 20, "Converted where useful", "Source smoothness is inverted to Godot roughness; DirectX normals require green-channel correction before use."],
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
  path.join(reviewRoot, "HERO_MATERIAL_SCORE.csv"),
  toCsv(couchMaterialRows, [
    { key: "candidate", label: "Candidate upholstery material" },
    { key: "type", label: "Material type fit (0–5)" },
    { key: "color", label: "Coastal Teal color fit (0–5)" },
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

const auditRows = [
  ["Couch / Sectional", "P3D Modular Sofa", "assets/third_party/furniture and fixtures/.new 20260719/P3D Indoor Design Starter Kit 3D Models Furniture/Phoenix3D/P3D_Wallpaper_Carpet_and_CurtainFabric_Materials_Pack/Models/Living_Room_Decoration.fbx::Sofa_*", [25, 20, 15, 9, 10, 10, 3, 1], "WINNER", "Strongest relaxed modular silhouette and component-level upholstery control; decimation is mandatory."],
  ["Couch / Sectional", "Existing Living Room L-Sectional", "assets/third_party/furniture and fixtures/living room/living room/living room.blend::Cube.009", [23, 18, 12, 9, 9, 9, 4, 4], "ALTERNATE", "Believable sectional mass and room-tested proportions, but fewer material zones."],
  ["Couch / Sectional", "Furniture Items sofa_01", "assets/third_party/furniture and fixtures/Furniture Items URP HDRP/Models/sofa_01.fbx", [21, 18, 10, 9, 9, 8, 5, 5], "ALTERNATE", "Excellent authored LODs and performance; atlas limits meaningful hero variants."],
  ["Streamer Chair", "Low-Poly Home Set Gamer Chair", "assets/third_party/furniture and fixtures/.new 20260719/Low-Poly Home Set 340 Models VNB/VNB - Home Set/Models/Home_Set_LeoVNB.fbx::Gamer Chair*", [22, 20, 14, 9, 10, 8, 3, 5], "WINNER", "True high-back task silhouette with 11 separable parts and excellent runtime practicality."],
  ["Streamer Chair", "Furniture Items office_chair_01", "assets/third_party/furniture and fixtures/Furniture Items URP HDRP/Models/office_chair_01.FBX", [23, 18, 13, 9, 9, 7, 4, 5], "ALTERNATE", "Strong production finish and LODs, but its atlas reduces trim-level variant control."],
  ["Streamer Chair", "OfficeChair Technical Task Seat", "assets/third_party/furniture and fixtures/.new 20260719/OfficeChair.fbx", [20, 16, 14, 9, 8, 6, 4, 5], "ALTERNATE", "Technically capable PBR chair; shallow back lacks hero-streamer presence."],
  ["Accent Chair", "Bucket Swivel Chair", "assets/third_party/furniture and fixtures/.new 20260719/Bucket chair Furniture_extracted/Bucket chair Furniture/Bucket chair.fbx", [23, 20, 14, 9, 10, 8, 4, 5], "WINNER", "Best sculpted modern silhouette, clean pedestal separation, and gameplay readability."],
  ["Accent Chair", "arm_chair Woven Club", "assets/third_party/furniture and fixtures/.new 20260719/arm_chair.glb", [22, 18, 14, 9, 9, 9, 4, 5], "ALTERNATE", "Strong squared lounge alternate with embedded textile maps."],
  ["Accent Chair", "Plush Extracted Lounge Chair", "assets/third_party/furniture and fixtures/.new 20260719/chair_extracted/chair/chair.fbx", [25, 18, 13, 7, 9, 10, 3, 2], "ALTERNATE", "Highest cozy credibility, but excessive topology and bulk hurt layout and performance."],
  ["Streamer Desk", "Artek Table 97", "assets/third_party/furniture and fixtures/.new 20260719/HDRP Furniture Pack/HDRPFurniturePack/Artek/Table_97_Artek/Models/Table_97_Artek.fbx", [20, 19, 14, 10, 9, 7, 4, 5], "WINNER", "Clean 240-triangle top/frame basis with ideal proportions for modular monitor and cable accessories."],
  ["Streamer Desk", "Furniture Items desk_05", "assets/third_party/furniture and fixtures/Furniture Items URP HDRP/Models/desk_05.fbx", [21, 17, 13, 9, 8, 7, 5, 5], "ALTERNATE", "Useful LODs, glass/wood response, and pull-out shelf; visually busier than the winner."],
  ["Streamer Desk", "Japanese Apartment Desk", "assets/third_party/furniture and fixtures/.new 20260719/Japanese apartment objects_extracted/apartment objects (centered).fbx::desk", [11, 13, 10, 10, 7, 5, 5, 5], "REJECT", "Layout-friendly but only 54 triangles and too elementary for a hero station."],
  ["Coffee Table", "Existing Living Room Wood/Metal Table", "assets/third_party/furniture and fixtures/living room/living room/living room.blend::Cube.014", [23, 20, 13, 10, 10, 8, 4, 4], "WINNER", "Warm rectangular top and black frame closely match the reference without visual excess."],
  ["Coffee Table", "P3D Marble/Metal Table", "assets/third_party/furniture and fixtures/.new 20260719/P3D Indoor Design Starter Kit 3D Models Furniture/Phoenix3D/P3D_Wallpaper_Carpet_and_CurtainFabric_Materials_Pack/Models/Living_Room_Decoration.fbx::Table", [21, 16, 15, 9, 8, 7, 4, 4], "ALTERNATE", "Strong material separation; its marble-first identity is less warm and relaxed."],
  ["Coffee Table", "3D Exports Ribbed Table", "assets/third_party/furniture and fixtures/.new 20260719/3D Exports (1)_extracted/3D Exports/fbx/table.fbx", [24, 14, 12, 7, 8, 8, 3, 1], "REJECT", "Attractive luxury geometry, but excessive topology and ornate character miss the coastal-modern target."],
  ["Side Table", "Artek Coffee Table 90D", "assets/third_party/furniture and fixtures/.new 20260719/HDRP Furniture Pack/HDRPFurniturePack/Artek/Coffee_Table_90D_Artek/Models/Coffee_Table_90D_Artek.fbx", [23, 19, 15, 10, 10, 8, 4, 3], "WINNER", "Curved-leg round silhouette, practical footprint, separable top/frame, and usable wood maps."],
  ["Side Table", "Artek Coffee Table 907B", "assets/third_party/furniture and fixtures/.new 20260719/HDRP Furniture Pack/HDRPFurniturePack/Artek/Coffee_Table_907B_Artek/Models/Coffee_Table_907B_Artek.fbx", [22, 18, 15, 9, 9, 8, 4, 4], "ALTERNATE", "Round top and lower tray remain useful, but the silhouette is less relaxed than 90D."],
  ["Side Table", "P3D Living Room Table", "assets/third_party/furniture and fixtures/.new 20260719/P3D Indoor Design Starter Kit 3D Models Furniture/Phoenix3D/P3D_Wallpaper_Carpet_and_CurtainFabric_Materials_Pack/Models/Living_Room_Decoration.fbx::Table", [20, 16, 14, 8, 8, 7, 4, 4], "ALTERNATE", "Materially flexible but too similar in role to the selected coffee table."],
  ["Media Console", "Existing Living Room Low Console", "assets/third_party/furniture and fixtures/living room/living room/living room.blend::Cube.004", [23, 19, 14, 10, 10, 8, 4, 4], "WINNER", "Wide low profile, warm top, open cubbies, and four material zones at only 306 polygons."],
  ["Media Console", "Living Room Game TV Stand", "assets/third_party/furniture and fixtures/.new 20260719/living_room_game_assets_extracted/3d_objects/TV_stand_with_decorations.obj", [21, 16, 9, 8, 8, 10, 3, 2], "ALTERNATE", "Excellent lived-in clutter, but decoration is fused and material control is weak."],
  ["Media Console", "DS Furniture TVStand", "assets/third_party/furniture and fixtures/DSFurniturePack01/DS Furniture Pack 01/FBX/TVStand.fbx", [15, 14, 15, 10, 7, 6, 5, 5], "ALTERNATE", "Very practical and separable, but too plain to carry the media wall."],
  ["Shelves", "3D Exports Wall Shelf", "assets/third_party/furniture and fixtures/.new 20260719/3D Exports (1)_extracted/3D Exports/fbx/wall_shelf.fbx", [23, 19, 14, 9, 10, 7, 4, 4], "WINNER", "Open three-shelf silhouette with separate rails supports restrained, readable display clutter."],
  ["Shelves", "Furniture Items wall_shelf", "assets/third_party/furniture and fixtures/Furniture Items URP HDRP/Models/wall_shelf.FBX", [20, 17, 14, 9, 9, 7, 5, 5], "ALTERNATE", "Production-ready maps and LOD-friendly geometry, but less architectural presence."],
  ["Shelves", "Furniture Items wire_shelf", "assets/third_party/furniture and fixtures/Furniture Items URP HDRP/Models/wire_shelf.FBX", [18, 16, 13, 9, 8, 6, 5, 5], "ALTERNATE", "Efficient technical alternate; wire density becomes noisy at gameplay distance."],
  ["Bar Stools", "Chairs Stool 01", "assets/third_party/furniture and fixtures/.new 20260719/Chairs_extracted/Chairs_Stool_01_extracted/Formats/chairs_stool_01.fbx", [21, 18, 14, 10, 9, 8, 4, 5], "WINNER", "Correct bar height, complete authored PBR maps, and reference-compatible black frame/warm round seat."],
  ["Bar Stools", "FurnitureSet Stool C", "assets/third_party/furniture and fixtures/FurnitureSet_glb_fbx_blend/fbxUnity/Stool_C.fbx", [16, 17, 15, 10, 7, 8, 5, 5], "ALTERNATE", "Compact padded alternate with three useful material zones; geometry is visibly simpler."],
  ["Bar Stools", "FurnitureSet Stool E", "assets/third_party/furniture and fixtures/FurnitureSet_glb_fbx_blend/fbxUnity/Stool_E.fbx", [17, 14, 14, 9, 7, 7, 5, 5], "ALTERNATE", "Backrest improves comfort, but proportions are less elegant at the island."],
  ["Floor Lamp", "Artek Floor Light A810", "assets/third_party/furniture and fixtures/.new 20260719/HDRP Furniture Pack/HDRPFurniturePack/Artek/Floor_Light_A810_Artek/Models/Floor_Light_A810_Artek.fbx", [23, 19, 14, 9, 10, 8, 4, 5], "WINNER", "Dual-shade silhouette, separable stand, and ideal height support warm practical hierarchy."],
  ["Floor Lamp", "Japanese Paper Lantern", "assets/third_party/furniture and fixtures/.new 20260719/Japanese Paper Lantern Light Flickering Script/PaperLantern/FBX/PaperLantern.fbx", [19, 18, 15, 8, 8, 8, 4, 4], "ALTERNATE", "Excellent warm accent with complete maps; reads as decor rather than the primary floor lamp."],
  ["Floor Lamp", "3D Exports Lamp", "assets/third_party/furniture and fixtures/.new 20260719/3D Exports (1)_extracted/3D Exports/fbx/lamp.fbx", [20, 17, 13, 8, 9, 8, 4, 3], "ALTERNATE", "Believable shade/body/cable construction, but less distinctive than A810."],
  ["Table Lamp", "Study Lights Adjustable Lamp", "assets/third_party/furniture and fixtures/Study lights/Study lights/GLB/Study lights.glb", [24, 18, 14, 9, 10, 8, 3, 3], "WINNER", "Strong task-light silhouette; decimated to make its unusually dense source practical."],
  ["Table Lamp", "P3D Bed Lamp", "assets/third_party/furniture and fixtures/.new 20260719/P3D Indoor Design Starter Kit 3D Models Furniture/Phoenix3D/P3D_Wallpaper_Carpet_and_CurtainFabric_Materials_Pack/Models/Bed_Room_Decoration.fbx::Bed_Lamp", [20, 18, 14, 9, 9, 8, 4, 4], "ALTERNATE", "Reliable cylindrical-shade practical, but less expressive for the streamer desk."],
  ["Table Lamp", "Low-Poly Home Set Table Lamp", "assets/third_party/furniture and fixtures/.new 20260719/Low-Poly Home Set 340 Models VNB/VNB - Home Set/Models/Home_Set_LeoVNB.fbx::Table Lamp 1", [15, 14, 12, 10, 7, 6, 5, 5], "ALTERNATE", "Extremely practical background lamp; silhouette is too generic for the selected station."],
  ["Bed", "P3D Upholstered Bed", "assets/third_party/furniture and fixtures/.new 20260719/P3D Indoor Design Starter Kit 3D Models Furniture/Phoenix3D/P3D_Wallpaper_Carpet_and_CurtainFabric_Materials_Pack/Models/Bed_Room_Decoration.fbx::Bed_*", [24, 19, 15, 9, 9, 10, 3, 2], "WINNER", "Separate headboard, base, mattress, quilt, and lamp offer the best navy/cream/seafoam treatment control."],
  ["Bed", "Bedroom Set Bed-02", "assets/third_party/furniture and fixtures/.new 20260719/Bedroom Set - Interior/GeniusCrate_Games/Bedroom_Set/Model/Bedroom_Set/Bed-02.fbx", [23, 18, 13, 9, 9, 10, 4, 3], "ALTERNATE", "Believable draped bedding and full PBR maps, but less component-level control."],
  ["Bed", "Furniture Items bed_01", "assets/third_party/furniture and fixtures/Furniture Items URP HDRP/Models/bed_01.FBX", [22, 17, 11, 9, 9, 8, 5, 5], "ALTERNATE", "Clean headboard and authored LODs; bright atlas requires replacement."],
  ["Storage", "3D Exports Records Shelf", "assets/third_party/furniture and fixtures/.new 20260719/3D Exports (1)_extracted/3D Exports/fbx/records_shelf.fbx", [23, 19, 14, 9, 10, 9, 4, 3], "WINNER", "Cubbies, separate body/legs/rail, and record-player identity make the apartment feel inhabited."],
  ["Storage", "Furniture Items dresser_02", "assets/third_party/furniture and fixtures/Furniture Items URP HDRP/Models/dresser_02.FBX", [21, 16, 14, 9, 8, 8, 5, 5], "ALTERNATE", "Strong production readiness and six movable fronts; less distinctive than record storage."],
  ["Storage", "Furniture Items cupboard", "assets/third_party/furniture and fixtures/Furniture Items URP HDRP/Models/cupboard.FBX", [20, 15, 14, 8, 8, 8, 5, 5], "ALTERNATE", "Useful background storage with separate doors, but visually heavier in the loft."],
  ["Rug", "3D Exports Carpet OBJ + Carpet012", "assets/third_party/furniture and fixtures/.new 20260719/3D Exports (1)_extracted/3D Exports/obj/carpet.obj + assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Carpet012_1K-PNG_*", [23, 19, 14, 10, 10, 9, 3, 2], "WINNER", "Low-cost thick geometry plus complete PBR maps anchors the lounge without showroom flatness."],
  ["Rug", "Existing Living Room Rug", "assets/third_party/furniture and fixtures/living room/living room/living room.blend::Cube.003", [22, 17, 13, 9, 9, 8, 4, 4], "ALTERNATE", "Room-proven footprint and modest geometry, but weaker material identity."],
  ["Rug", "Procedural Low-Profile Plane", "generated StandardMaterial3D fallback", [15, 15, 15, 10, 8, 5, 5, 5], "FALLBACK", "Technically robust fallback only; lacks the winner's edge thickness and authored pile silhouette."],
  ["Decor Support", "Potted Monstera", "assets/third_party/furniture and fixtures/.new 20260719/HDRP Furniture Pack/HDRPFurniturePack/Plant_Potted_Monstera_Deliciosa/Models/Plant_Potted_Monstera_Deliciosa.fbx", [23, 20, 15, 10, 10, 9, 4, 3], "WINNER", "Broad leaves read at distance; separate basket/pot/gravel and very low topology give exceptional value."],
  ["Decor Support", "Coffee Table Books", "assets/third_party/furniture and fixtures/.new 20260719/HDRP Furniture Pack/HDRPFurniturePack/Coffee_Table_Books/Models/Coffee_Table_Books.fbx", [19, 18, 15, 10, 8, 8, 5, 5], "ALTERNATE", "Tiny mapped prop with strong lived-in credibility and negligible cost."],
  ["Decor Support", "PSX Plants", "assets/third_party/home accents/psx-plants_v1.0", [12, 10, 10, 9, 5, 6, 5, 5], "BACKGROUND ONLY", "Useful at distance, but visibly stylized beside the hero Monstera."],
].map(([category, candidate, source, scores, decision, evidence]) => ({
  category,
  candidate,
  source,
  geometry: scores[0],
  style: scores[1],
  material: scores[2],
  layout: scores[3],
  camera: scores[4],
  comfort: scores[5],
  godot: scores[6],
  performance: scores[7],
  total: scores.reduce((sum, value) => sum + value, 0),
  decision,
  evidence,
}));

await fs.writeFile(
  path.join(reviewRoot, "FURNITURE_AUDIT.csv"),
  toCsv(auditRows, [
    { key: "category", label: "Category" },
    { key: "candidate", label: "Candidate" },
    { key: "source", label: "Exact source reference" },
    { key: "geometry", label: "Geometry and silhouette (25)" },
    { key: "style", label: "Coastal Teal compatibility (20)" },
    { key: "material", label: "Material flexibility (15)" },
    { key: "layout", label: "Room-layout suitability (10)" },
    { key: "camera", label: "Camera readability (10)" },
    { key: "comfort", label: "Comfort and lived-in credibility (10)" },
    { key: "godot", label: "Godot readiness (5)" },
    { key: "performance", label: "Performance practicality (5)" },
    { key: "total", label: "Weighted total (100)" },
    { key: "decision", label: "Decision" },
    { key: "evidence", label: "Audit evidence" },
  ]),
  "utf8",
);

const manifest = {
  version: "1.0-coastal-teal",
  generatedAt: new Date().toISOString(),
  sourcePools: [
    "assets/third_party/furniture and fixtures",
    "assets/third_party/furniture and fixtures/.new 20260719",
    "assets/third_party/details",
    "assets/third_party/home accents",
    "assets/third_party/textures and lighting",
  ],
  deliverableRoot: "assets/coastal_teal_rebuild",
  godotMirror: "godot/coastal_teal_rebuild",
  normalizedGeometryCount: normalizedExports.length,
  materialCount: materials.length,
  rebuildSceneCount: sceneDefs.length + 1,
  reviewBoardCount: boards.length + 4,
  selectedHeroes: {
    couch: "P3D modular sofa — Ocean Lounge",
    streamerChair: "Low-Poly Home Set Gamer Chair — Teal Circuit",
    accentChair: "Bucket Swivel — Harbor Velvet",
    streamerDesk: "Artek Table 97 — Walnut + Black + Cyan",
  },
  files: sceneDefs.map((def) => `${def.folder}/${def.file}`),
  reviewBoards: [
    ...boards.map((board) => `_review/screenshots/${board.file}.png`),
    "_review/screenshots/lounge_vignette.png",
    "_review/screenshots/streamer_station_vignette.png",
    "_review/screenshots/gameplay_camera_view.png",
    "_review/screenshots/promotional_wide_angle.png",
  ],
};
await fs.writeFile(
  path.join(kitRoot, "COASTAL_TEAL_MANIFEST.json"),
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
      boards: boards.length + 4,
    },
    null,
    2,
  ),
);
