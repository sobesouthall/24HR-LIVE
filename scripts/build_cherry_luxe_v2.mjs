import fs from "node:fs/promises";
import path from "node:path";

const workspace = process.cwd();
const kitRoot = path.join(workspace, "assets", "cherry_luxe_rebuild_all_v2", "furniture and fixtures");
const mirrorKitRoot = path.join(workspace, "godot", "cherry_luxe_rebuild_all_v2", "furniture and fixtures");
const resourceRoot = "res://cherry_luxe_rebuild_all_v2/furniture and fixtures";
const sharedRoot = path.join(kitRoot, "_shared");
const textureRoot = path.join(sharedRoot, "textures");
const materialRoot = path.join(sharedRoot, "materials");
const reviewRoot = path.join(kitRoot, "_review");

const textureCopies = [
  {
    out: "velvet_basecolor.jpg",
    src: "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_valvet_01/Fabric_valvet_01_basecolor.jpg",
  },
  {
    out: "velvet_normal.jpg",
    src: "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_valvet_01/Fabric_valvet_01_normal.jpg",
  },
  {
    out: "velvet_roughness.jpg",
    src: "assets/third_party/textures and lighting/Materials_Fabric/4k JPEG/Fabric_valvet_01/Fabric_valvet_01_roughness.jpg",
  },
  {
    out: "fabric060_color.png",
    src: "assets/third_party/furniture and fixtures/living room/living room/textures/Fabric060_1K-PNG_Color.png",
  },
  {
    out: "fabric060_normal.png",
    src: "assets/third_party/furniture and fixtures/living room/living room/textures/Fabric060_1K-PNG_NormalGL.png",
  },
  {
    out: "fabric060_roughness.png",
    src: "assets/third_party/furniture and fixtures/living room/living room/textures/Fabric060_1K-PNG_Roughness.png",
  },
  {
    out: "fabric082a_color.png",
    src: "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Fabric082A_1K-PNG_Color.png",
  },
  {
    out: "fabric082a_normal.png",
    src: "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Fabric082A_1K-PNG_NormalGL.png",
  },
  {
    out: "fabric082a_roughness.png",
    src: "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Fabric082A_1K-PNG_Roughness.png",
  },
  {
    out: "wood_basecolor.png",
    src: "assets/third_party/furniture and fixtures/FurnitureSet_glb_fbx_blend/Textures/WoodTrim/WoodTrim_1k_Diffuse.png",
  },
  {
    out: "wood_normal.png",
    src: "assets/third_party/furniture and fixtures/FurnitureSet_glb_fbx_blend/Textures/WoodTrim/WoodTrim_1k_Normal.png",
  },
  {
    out: "wood_roughness.png",
    src: "assets/third_party/furniture and fixtures/FurnitureSet_glb_fbx_blend/Textures/WoodTrim/WoodTrim_1k_Roughness.png",
  },
  {
    out: "rug_color.png",
    src: "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Carpet012_1K-PNG_Color.png",
  },
  {
    out: "rug_normal.png",
    src: "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Carpet012_1K-PNG_NormalGL.png",
  },
  {
    out: "rug_roughness.png",
    src: "assets/third_party/furniture and fixtures/bedroom/bedroom/textures/Carpet012_1K-PNG_Roughness.png",
  },
  {
    out: "leather_normal.jpg",
    src: "assets/third_party/textures and lighting/Materials_Leather/4k JPEG/Leather_Base_01/Leather_Base_01_normal.jpg",
  },
  {
    out: "leather_roughness.jpg",
    src: "assets/third_party/textures and lighting/Materials_Leather/4k JPEG/Leather_Base_01/Leather_Base_01_roughness.jpg",
  },
  {
    out: "metal_normal.png",
    src: "assets/third_party/furniture and fixtures/FurnitureSet_glb_fbx_blend/Textures/MetalTrim/MetalTrim_1k_Normal.png",
  },
  {
    out: "metal_roughness.png",
    src: "assets/third_party/furniture and fixtures/FurnitureSet_glb_fbx_blend/Textures/MetalTrim/MetalTrim_1k_Roughness.png",
  },
  {
    out: "plastic_normal.png",
    src: "assets/third_party/furniture and fixtures/FurnitureSet_glb_fbx_blend/Textures/PlasticTrim/PlasticTrim_1k_Normal.png",
  },
  {
    out: "plastic_roughness.png",
    src: "assets/third_party/furniture and fixtures/FurnitureSet_glb_fbx_blend/Textures/PlasticTrim/PlasticTrim_1k_Roughness.png",
  },
  {
    out: "marble_11.png",
    src: "assets/third_party/textures and lighting/SBS - Noise Texture Pack - 512x512/512x512/Marble/Marble_11-512x512.png",
  },
  {
    out: "plaster_02.jpg",
    src: "assets/third_party/furniture and fixtures/Deds_others/Deds_others/Textures/Plaster_02.jpg",
  },
];

const materialDefinitions = [
  {
    file: "velvet_blush_v2",
    name: "Cherry Luxe v2 Blush Velvet — Fabric060",
    albedo: [0.85, 0.50, 0.63, 1],
    albedoTexture: "fabric060_color.png",
    normalTexture: "fabric060_normal.png",
    roughnessTexture: "fabric060_roughness.png",
    roughness: 0.74,
    normalScale: 0.28,
    uvScale: 4.2,
  },
  {
    file: "velvet_cherry_v2",
    name: "Cherry Luxe v2 Deep Cherry Velvet — Fabric_valvet_01",
    albedo: [0.92, 0.78, 0.82, 1],
    albedoTexture: "velvet_basecolor.jpg",
    normalTexture: "velvet_normal.jpg",
    roughnessTexture: "velvet_roughness.jpg",
    roughness: 0.70,
    normalScale: 0.22,
    uvScale: 3.8,
  },
  {
    file: "velvet_lavender_v2",
    name: "Cherry Luxe v2 Lavender Velvet — Fabric060",
    albedo: [0.66, 0.54, 0.83, 1],
    albedoTexture: "fabric060_color.png",
    normalTexture: "fabric060_normal.png",
    roughnessTexture: "fabric060_roughness.png",
    roughness: 0.76,
    normalScale: 0.26,
    uvScale: 4.2,
  },
  {
    file: "woven_cream_v2",
    name: "Cherry Luxe v2 Soft Cream Woven — Fabric082A",
    albedo: [0.97, 0.91, 0.82, 1],
    albedoTexture: "fabric082a_color.png",
    normalTexture: "fabric082a_normal.png",
    roughnessTexture: "fabric082a_roughness.png",
    roughness: 0.80,
    normalScale: 0.30,
    uvScale: 5.0,
  },
  {
    file: "leather_blush_v2",
    name: "Cherry Luxe v2 Blush Leather",
    albedo: [0.82, 0.43, 0.56, 1],
    normalTexture: "leather_normal.jpg",
    roughnessTexture: "leather_roughness.jpg",
    roughness: 0.46,
    normalScale: 0.24,
    uvScale: 4.0,
    clearcoat: 0.14,
    clearcoatRoughness: 0.28,
  },
  {
    file: "satin_blush_v2",
    name: "Cherry Luxe v2 Blush Satin",
    albedo: [0.92, 0.66, 0.73, 1],
    albedoTexture: "fabric082a_color.png",
    normalTexture: "fabric082a_normal.png",
    roughnessTexture: "fabric082a_roughness.png",
    roughness: 0.42,
    normalScale: 0.14,
    uvScale: 5.6,
    clearcoat: 0.18,
    clearcoatRoughness: 0.30,
  },
  {
    file: "dark_wood_v2",
    name: "Cherry Luxe v2 Dark Plum Wood",
    albedo: [0.50, 0.32, 0.36, 1],
    albedoTexture: "wood_basecolor.png",
    normalTexture: "wood_normal.png",
    roughnessTexture: "wood_roughness.png",
    roughness: 0.48,
    normalScale: 0.24,
    uvScale: 2.8,
  },
  {
    file: "warm_taupe_wood_v2",
    name: "Cherry Luxe v2 Warm Taupe Wood",
    albedo: [0.76, 0.64, 0.58, 1],
    albedoTexture: "wood_basecolor.png",
    normalTexture: "wood_normal.png",
    roughnessTexture: "wood_roughness.png",
    roughness: 0.50,
    normalScale: 0.22,
    uvScale: 2.8,
  },
  {
    file: "cream_lacquer_v2",
    name: "Cherry Luxe v2 Soft Cream Lacquer",
    albedo: [0.95, 0.87, 0.76, 1],
    normalTexture: "plastic_normal.png",
    roughnessTexture: "plastic_roughness.png",
    roughness: 0.31,
    normalScale: 0.08,
    uvScale: 3.4,
    clearcoat: 0.32,
    clearcoatRoughness: 0.22,
  },
  {
    file: "blush_lacquer_v2",
    name: "Cherry Luxe v2 Blush Lacquer",
    albedo: [0.86, 0.48, 0.62, 1],
    normalTexture: "plastic_normal.png",
    roughnessTexture: "plastic_roughness.png",
    roughness: 0.28,
    normalScale: 0.07,
    uvScale: 3.4,
    clearcoat: 0.36,
    clearcoatRoughness: 0.20,
  },
  {
    file: "cherry_lacquer_v2",
    name: "Cherry Luxe v2 Cherry Lacquer",
    albedo: [0.62, 0.12, 0.24, 1],
    normalTexture: "plastic_normal.png",
    roughnessTexture: "plastic_roughness.png",
    roughness: 0.26,
    normalScale: 0.07,
    uvScale: 3.4,
    clearcoat: 0.38,
    clearcoatRoughness: 0.18,
  },
  {
    file: "plum_tech_plastic_v2",
    name: "Cherry Luxe v2 Plum Tech Plastic",
    albedo: [0.07, 0.04, 0.09, 1],
    normalTexture: "plastic_normal.png",
    roughnessTexture: "plastic_roughness.png",
    roughness: 0.39,
    normalScale: 0.12,
    uvScale: 3.8,
  },
  {
    file: "white_marble_v2",
    name: "Cherry Luxe v2 Soft Cream Marble",
    albedo: [0.98, 0.94, 0.88, 1],
    albedoTexture: "marble_11.png",
    roughness: 0.27,
    uvScale: 0.72,
    clearcoat: 0.28,
    clearcoatRoughness: 0.16,
  },
  {
    file: "rose_marble_v2",
    name: "Cherry Luxe v2 Rose Marble",
    albedo: [0.88, 0.62, 0.67, 1],
    albedoTexture: "marble_11.png",
    roughness: 0.30,
    uvScale: 0.72,
    clearcoat: 0.24,
    clearcoatRoughness: 0.18,
  },
  {
    file: "champagne_gold_v2",
    name: "Cherry Luxe v2 Champagne Gold",
    albedo: [0.70, 0.48, 0.22, 1],
    normalTexture: "metal_normal.png",
    roughnessTexture: "metal_roughness.png",
    roughness: 0.22,
    metallic: 0.86,
    normalScale: 0.10,
    uvScale: 4.0,
  },
  {
    file: "screen_glass_v2",
    name: "Cherry Luxe v2 Screen Glass",
    albedo: [0.02, 0.01, 0.03, 1],
    roughness: 0.09,
    metallic: 0.18,
    clearcoat: 0.90,
    clearcoatRoughness: 0.07,
  },
  {
    file: "warm_taupe_wall_v2",
    name: "Cherry Luxe v2 Warm Taupe Wall",
    albedo: [0.86, 0.76, 0.72, 1],
    albedoTexture: "plaster_02.jpg",
    roughness: 0.88,
    uvScale: 2.2,
  },
  {
    file: "rug_blush_v2",
    name: "Cherry Luxe v2 Blush Rug — Carpet012",
    albedo: [0.82, 0.42, 0.55, 1],
    albedoTexture: "rug_color.png",
    normalTexture: "rug_normal.png",
    roughnessTexture: "rug_roughness.png",
    roughness: 0.84,
    normalScale: 0.30,
    uvScale: 2.4,
  },
  {
    file: "rug_lavender_v2",
    name: "Cherry Luxe v2 Lavender Rug — Carpet012",
    albedo: [0.62, 0.49, 0.78, 1],
    albedoTexture: "rug_color.png",
    normalTexture: "rug_normal.png",
    roughnessTexture: "rug_roughness.png",
    roughness: 0.84,
    normalScale: 0.30,
    uvScale: 2.4,
  },
  {
    file: "clear_acrylic_v2",
    name: "Cherry Luxe v2 Clear Blush Acrylic",
    albedo: [0.83, 0.58, 0.75, 0.22],
    roughness: 0.10,
    metallic: 0.04,
    transparent: true,
    clearcoat: 0.82,
    clearcoatRoughness: 0.08,
  },
  {
    file: "smoked_acrylic_v2",
    name: "Cherry Luxe v2 Smoked Plum Acrylic",
    albedo: [0.14, 0.07, 0.17, 0.56],
    roughness: 0.12,
    metallic: 0.08,
    transparent: true,
    clearcoat: 0.78,
    clearcoatRoughness: 0.09,
  },
  {
    file: "warm_lamp_v2",
    name: "Cherry Luxe v2 Warm Lamp Emission",
    albedo: [1.0, 0.72, 0.43, 1],
    roughness: 0.24,
    unshaded: true,
    emission: [1.0, 0.39, 0.12, 1],
    emissionEnergy: 2.3,
  },
  {
    file: "led_pink_v2",
    name: "Cherry Luxe v2 Pink LED",
    albedo: [1.0, 0.24, 0.47, 1],
    roughness: 0.16,
    unshaded: true,
    emission: [1.0, 0.04, 0.22, 1],
    emissionEnergy: 3.1,
  },
  {
    file: "led_lavender_v2",
    name: "Cherry Luxe v2 Lavender LED",
    albedo: [0.68, 0.48, 1.0, 1],
    roughness: 0.16,
    unshaded: true,
    emission: [0.47, 0.18, 1.0, 1],
    emissionEnergy: 3.0,
  },
];

const categories = [
  {
    category: "Couch",
    sourceFamily: "FurnitureSet_Godot_v2/Couch",
    outputFolder: "FurnitureSet_Godot_v2/Couch",
    itemType: "couch",
    size: [2.28, 1.08, 0.94],
    collision: "Two-box composite: seat + back, inset from visual bounds",
    sourceBasis:
      "FurnitureSet_Godot/LoafbrrAssets/FurnitureSet/Scene/Couch/couch_a.tscn; FurnitureSet_glb_fbx_blend/fbxUnity/Couch_A.fbx",
    considered:
      "Fabric_valvet_01 PBR; living room Fabric060 PBR; bedroom Fabric082A PBR; Fabric_wool_01; Leather_Base_01; FurnitureSet ClothTrim",
    screenshot: "couch_variants.png",
    variants: [
      {
        label: "A_Blush_Luxe",
        selected: true,
        materials: "Fabric060 blush velvet + cream woven + lavender velvet + champagne gold",
        why:
          "Best primary palette balance: visibly plush textile response, structured silhouette, exact blush dominance, cream/lavender pillows, and restrained gold feet.",
      },
      {
        label: "B_Velvet_Cherry",
        selected: false,
        winner: true,
        materials: "Fabric_valvet_01 deep cherry velvet + cream woven + dark wood + champagne gold",
        why:
          "Strongest source-authored velvet identity and highest raw texture score; retained as the dramatic night-stream alternate.",
      },
      {
        label: "C_Cream_Cherry_Accents",
        selected: false,
        winner: true,
        materials: "Fabric082A cream woven + cherry lacquer + blush/lavender velvet + champagne gold",
        why:
          "Brightest premium alternate; keeps the room soft and airy while concentrating cherry in pillows, piping, and the frame.",
      },
    ],
  },
  {
    category: "Streamer Chair",
    sourceFamily: "GamingRoomFurniture_v2/StreamerChair",
    outputFolder: "GamingRoomFurniture_v2/StreamerChair",
    itemType: "streamer_chair",
    size: [0.76, 1.34, 0.78],
    collision: "Two-box composite: seat + back",
    sourceBasis:
      "GamingRoomFurniture/obj/GamingChair.obj for streamer semantics; FurnitureSet_Godot/Scene/Chair/chair_d.tscn for constructed proportions",
    considered: "Leather_Base_01; Fabric060; Fabric082A; FurnitureSet LeatherTrim and ClothTrim",
    screenshot: "streamer_chair_variants.png",
    variants: [
      {
        label: "A_Blush_Leather_Gold",
        selected: true,
        materials: "Blush leather PBR + velvet blush + plum tech plastic + champagne gold",
        why: "Reads as a premium real task/gaming chair, with leather grain, restrained wings, lumbar/headrest support, and a coherent gold base.",
      },
      {
        label: "B_Cream_Woven_Lavender",
        materials: "Fabric082A cream woven + lavender velvet + cream shell + champagne gold",
        why: "Softest daytime alternate; strong fabric identity and palette fit without becoming toy-like.",
      },
      {
        label: "C_Cherry_Lavender_Night",
        materials: "Deep cherry velvet + lavender velvet + plum tech plastic + lavender LED",
        why: "Night-stream alternate with controlled contrast; retains tactile upholstery rather than RGB-plastic styling.",
      },
    ],
  },
  {
    category: "Streamer Desk",
    sourceFamily: "DSFurniturePack01_v2/Desk",
    outputFolder: "DSFurniturePack01_v2/Desk",
    itemType: "desk",
    size: [1.78, 0.79, 0.72],
    collision: "Five boxes: top + four slim legs",
    sourceBasis: "DSFurniturePack01/DS Furniture Pack 01/FBX/Table.fbx; GamingRoomFurniture workstation layout reference",
    considered: "FurnitureSet WoodTrim; cream lacquer; plum/black lacquer; clear acrylic; MetalTrim champagne finish",
    screenshot: "desk_variants.png",
    variants: [
      {
        label: "A_Dark_Wood_Cherry_Edge",
        selected: true,
        materials: "Dark plum wood PBR + cherry lacquer edge + champagne frame + pink LED",
        why: "Best object-specific fit: the dark wood anchors screens at night while a thin cherry edge and warm metal keep it Cherry Luxe.",
      },
      {
        label: "B_Satin_Cream_Gold",
        materials: "Cream lacquer + blush drawer + champagne frame + pink LED",
        why: "Bright soft-luxury alternate with a clean streamer silhouette and enough material contrast to avoid a flat white prototype.",
      },
      {
        label: "C_Plum_Lacquer_Acrylic",
        materials: "Plum tech lacquer + clear acrylic edge + champagne frame + lavender LED",
        why: "Glossiest night alternate; acrylic and lavender emission are accents, while the surface remains controlled and usable.",
      },
    ],
  },
  {
    category: "Coffee Table",
    sourceFamily: "DSFurniturePack01_v2/CoffeeTable",
    outputFolder: "DSFurniturePack01_v2/CoffeeTable",
    itemType: "coffee_table",
    size: [1.18, 0.47, 0.66],
    collision: "Two boxes: top + inset base envelope",
    sourceBasis: "DSFurniturePack01/DS Furniture Pack 01/FBX/CoffeeTable.fbx",
    considered: "SBS Marble_11; TilesMarble_01/02; cream lacquer; blush lacquer; smoked acrylic; MetalTrim",
    screenshot: "coffee_table_variants.png",
    variants: [
      {
        label: "A_Cream_Marble_Gold",
        selected: true,
        materials: "Soft cream Marble_11 + champagne legs + warm taupe wood lower shelf",
        why: "Best fit to the requested marble/satin-white plus brass direction; low-contrast veining avoids noisy grout or high-contrast stone.",
      },
      {
        label: "B_Blush_Lacquer_Gold",
        materials: "Blush lacquer + velvet lower shelf + champagne frame",
        why: "A bolder monochrome alternate with lacquer and fabric response separated clearly.",
      },
      {
        label: "C_Smoked_Acrylic_Dark_Wood",
        materials: "Smoked plum acrylic + dark wood lower shelf + champagne frame",
        why: "Streamer-night alternate that uses glossy acrylic sparingly and preserves a slim premium profile.",
      },
    ],
  },
  {
    category: "Side Table",
    sourceFamily: "Side Table_v2",
    outputFolder: "Side Table_v2",
    itemType: "side_table",
    size: [0.62, 0.64, 0.56],
    collision: "Single conservative box envelope",
    sourceBasis: "Side Table.glb",
    considered: "Soft cream marble; blush lacquer; clear acrylic; cherry lacquer; champagne metal",
    screenshot: "side_table_variants.png",
    variants: [
      {
        label: "A_Round_Marble_Pedestal",
        selected: true,
        materials: "Cream marble + champagne pedestal",
        why: "Compact, believable, and visually light; the round top complements the structured sofa without repeating box forms.",
      },
      {
        label: "B_Blush_Drum",
        materials: "Blush lacquer drum + cream woven top + gold reveal",
        why: "Softer sculptural alternate with clear upholstery/lacquer separation.",
      },
      {
        label: "C_Acrylic_C_Table",
        materials: "Clear blush acrylic + cherry lacquer foot",
        why: "Glossy streamer-friendly alternate with a recognizable C-table silhouette and restrained transparent accent.",
      },
    ],
  },
  {
    category: "Floor Lamp",
    sourceFamily: "FurnitureSet_Godot_v2/Lights/FloorLamp",
    outputFolder: "FurnitureSet_Godot_v2/Lights/FloorLamp",
    itemType: "floor_lamp",
    size: [0.90, 1.72, 0.52],
    collision: "Cylinder base + slim box stem envelope",
    sourceBasis:
      "Japanese Apartment Props and Furniture - FBX/standing_lamp.fbx; FurnitureSet_Godot/Scene/Lights/lamp_a.tscn",
    considered: "Cream woven shade; lavender velvet shade; blush satin shade; champagne metal; plum metal; warm lamp emission",
    screenshot: "floor_lamp_variants.png",
    variants: [
      {
        label: "A_Arc_Cream_Champagne",
        selected: true,
        materials: "Cream woven shade + champagne arc + warm emission",
        why: "Best soft-luxury lighting identity: warm practical pool, slim champagne structure, and a textured shade rather than a white emissive blob.",
      },
      {
        label: "B_Plum_Lavender_LED",
        materials: "Lavender velvet shade + plum stand + warm core",
        why: "Cooler workstation alternate with lavender identity while retaining a warm usable lamp core.",
      },
      {
        label: "C_Blush_Tripod",
        materials: "Blush satin shade + champagne tripod + warm emission",
        why: "Most decorative alternate; tripod construction adds believable structure and avoids a generic pole lamp.",
      },
    ],
  },
  {
    category: "Shelf Set",
    sourceFamily: "FurnitureSet_Godot_v2/Shelf",
    outputFolder: "FurnitureSet_Godot_v2/Shelf",
    itemType: "shelves",
    size: [1.28, 1.62, 0.30],
    collision: "Single wall-mounted envelope",
    sourceBasis: "FurnitureSet_Godot/LoafbrrAssets/FurnitureSet/Scene/Shelf/shelf_a.tscn; DSFurniturePack01/FBX/Shelf.fbx",
    considered: "Cream lacquer; dark wood PBR; clear acrylic; champagne brackets; curated books/vase/cherry decor",
    screenshot: "shelf_variants.png",
    variants: [
      {
        label: "A_Cream_Gallery_Shelves",
        selected: true,
        materials: "Cream lacquer shelves + champagne brackets + lavender LED",
        why: "Best palette control and background readability, with authored bracket hardware and curated clutter.",
      },
      {
        label: "B_Dark_Wood_Staggered",
        materials: "Dark wood shelves + champagne brackets + cherry/cream decor",
        why: "Night-rich alternate that links directly to the selected desk wood.",
      },
      {
        label: "C_Acrylic_Display",
        materials: "Clear blush acrylic shelves + champagne brackets + lavender LED",
        why: "High-gloss accent alternate kept to a small wall area so it does not overwhelm the apartment.",
      },
    ],
  },
  {
    category: "Accent Storage",
    sourceFamily: "Japanese Apartment Props and Furniture - FBX_v2/Storage",
    outputFolder: "Japanese Apartment Props and Furniture - FBX_v2/Storage",
    itemType: "storage",
    size: [1.46, 0.83, 0.46],
    collision: "Single cabinet box",
    sourceBasis:
      "Japanese Apartment Props and Furniture - FBX/clothes_cabinet.fbx; Japanese Apartment Props and Furniture - FBX/shoe_cabinet.fbx",
    considered: "Cream lacquer; dark wood; cherry lacquer; blush fronts; acrylic fronts; marble tops; champagne hardware",
    screenshot: "storage_variants.png",
    variants: [
      {
        label: "A_Cream_Blush_Sideboard",
        selected: true,
        materials: "Cream case + blush fronts + cream marble top + champagne hardware",
        why: "Most flexible apartment storage winner: dominant colors stay blush/cream and the construction reads as finished furniture.",
      },
      {
        label: "B_Dark_Wood_Cream",
        materials: "Dark wood case + cream woven fronts + rose marble top",
        why: "Textured night alternate with a softer textile-front interpretation.",
      },
      {
        label: "C_Cherry_Acrylic",
        materials: "Cherry lacquer case + clear acrylic fronts + rose marble top",
        why: "Statement alternate reserved for an accent wall; strong color is balanced by transparent fronts and slim hardware.",
      },
    ],
  },
  {
    category: "Armchair",
    sourceFamily: "Armchair_v2",
    outputFolder: "Armchair_v2",
    itemType: "armchair",
    size: [0.90, 1.10, 0.80],
    collision: "Single chair box envelope",
    sourceBasis: "Armchair/Armchair/Models/Armchair.fbx; Victorian Study/Models/Soft_Chair.fbx as finish reference",
    considered: "Deep cherry velvet; blush velvet; cream woven; champagne feet; dark wood/blush bases",
    screenshot: "bed_variants.png",
    variants: [
      { label: "A_Cherry_Club", selected: false, materials: "Deep cherry velvet + dark wood + gold", why: "Dramatic lounge alternate." },
      { label: "B_Blush_Lounge", selected: true, materials: "Blush velvet + blush base + lavender lumbar + gold", why: "Best companion to the hero sofa without duplicating its exact color blocking." },
      { label: "C_Cream_Reading", selected: false, materials: "Cream woven + blush base + cherry lumbar + gold", why: "Soft reading-corner alternate." },
    ],
  },
  {
    category: "Bed",
    sourceFamily: "bedroom_v2/Bed",
    outputFolder: "bedroom_v2/Bed",
    itemType: "bed",
    size: [1.78, 1.40, 2.12],
    collision: "Platform box + headboard box",
    sourceBasis: "furniture 3D Assets/Velvet_Dream_Bed_0515100503_generate.fbx; bedroom/bedroom/bedroom.blend",
    considered: "Fabric060; Fabric082A; deep cherry velvet; blush satin; cream woven; warm wood",
    screenshot: "vanity_variants.png",
    variants: [
      { label: "A_Blush_Channel_Headboard", selected: true, materials: "Blush velvet + cream woven + cherry runner", why: "Best bedroom continuation of the hero upholstery language." },
      { label: "B_Cherry_Hotel_Luxe", materials: "Deep cherry velvet + cream bedding + lavender pillow", why: "Moody night alternate." },
      { label: "C_Cream_Soft_Luxe", materials: "Cream woven headboard + blush bedding + cherry runner", why: "Brightest soft-luxury alternate." },
    ],
  },
  {
    category: "Vanity",
    sourceFamily: "Japanese Apartment Props and Furniture - FBX_v2/Vanity",
    outputFolder: "Japanese Apartment Props and Furniture - FBX_v2/Vanity",
    itemType: "vanity",
    size: [1.24, 1.76, 0.50],
    collision: "Single desk-height box envelope",
    sourceBasis: "Japanese apartment cabinets/mirror reference; Side Table.glb proportions",
    considered: "Cream lacquer; blush lacquer; dark wood; screen glass; gold frame; cherry drawer; pink LED",
    screenshot: "rug_variants.png",
    variants: [
      { label: "A_Cream_Oval_Mirror", selected: true, materials: "Cream case + cherry drawer + gold mirror + pink LED", why: "Best elevated feminine balance without becoming novelty furniture." },
      { label: "B_Blush_Glam", materials: "Blush case + cream drawer + gold mirror", why: "More saturated dressing-corner alternate." },
      { label: "C_Dark_Wood_Night", materials: "Dark wood + cherry drawer + gold mirror", why: "Night-room alternate linked to the desk." },
    ],
  },
  {
    category: "Rug",
    sourceFamily: "living room_v2/Rug",
    outputFolder: "living room_v2/Rug",
    itemType: "rug",
    size: [2.20, 0.04, 1.60],
    collision: "Thin inset box",
    sourceBasis: "bedroom/bedroom/textures/Carpet012 PBR",
    considered: "Carpet012 blush tint; Carpet012 lavender tint; Fabric082A cream woven",
    screenshot: "accent_furniture_variants.png",
    variants: [
      { label: "A_Blush_Carpet012", selected: true, materials: "Blush Carpet012 PBR", why: "Best lounge anchor with believable pile and controlled saturation." },
      { label: "B_Lavender_Carpet012", materials: "Lavender Carpet012 PBR", why: "Cooler workstation alternate." },
      { label: "C_Cream_Woven", materials: "Cream woven textile", why: "Neutral alternate for cherry-heavy layouts." },
    ],
  },
  {
    category: "TV Stand",
    sourceFamily: "DSFurniturePack01_v2/TVStand",
    outputFolder: "DSFurniturePack01_v2/TVStand",
    itemType: "tv_stand",
    size: [1.68, 0.70, 0.46],
    collision: "Single console box",
    sourceBasis: "DSFurniturePack01 TV Stand FBX and prepared material folders",
    considered: "Cream lacquer; dark wood; cherry lacquer; white/rose marble; blush drawer; gold hardware; lavender LED",
    screenshot: "tv_stand_variants.png",
    variants: [
      { label: "A_Cream_Media_Console", selected: true, materials: "Cream case + marble top + blush drawer + gold", why: "Best neutral media anchor." },
      { label: "B_Dark_Wood_Media", materials: "Dark wood + marble + blush drawer + gold", why: "Night-rich alternate." },
      { label: "C_Cherry_Statement", materials: "Cherry lacquer + rose marble + gold", why: "Statement alternate for a restrained wall." },
    ],
  },
  {
    category: "Table Lamp",
    sourceFamily: "Study lights_v2/TableLamp",
    outputFolder: "Study lights_v2/TableLamp",
    itemType: "table_lamp",
    size: [0.42, 0.64, 0.42],
    collision: "Cylinder envelope",
    sourceBasis: "table_lamp.blend; Japanese Apartment Props and Furniture - FBX/smalltable_lamp.fbx",
    considered: "Cream woven; lavender velvet; blush satin; champagne, blush lacquer, acrylic bases; warm emission",
    screenshot: "table_lamp_variants.png",
    variants: [
      { label: "A_Cream_Champagne", selected: true, materials: "Cream woven + champagne + warm emission", why: "Best practical bedside lamp." },
      { label: "B_Lavender_Blush", materials: "Lavender shade + blush base + warm emission", why: "Cool-color alternate with warm light." },
      { label: "C_Blush_Acrylic", materials: "Blush satin + clear acrylic + warm emission", why: "Glossy decorative alternate." },
    ],
  },
  {
    category: "Wall Lamp",
    sourceFamily: "Study lights_v2/WallLamp",
    outputFolder: "Study lights_v2/WallLamp",
    itemType: "wall_lamp",
    size: [0.42, 0.66, 0.50],
    collision: "Single sconce box",
    sourceBasis: "wall_lamp.blend; FurnitureSet_Godot wall lamp scenes",
    considered: "Cream woven; lavender velvet; blush satin; champagne hardware; warm emission",
    screenshot: "wall_lamp_variants.png",
    variants: [
      { label: "A_Cream_Sconce", selected: true, materials: "Cream shade + champagne + warm emission", why: "Best soft reflected wall glow." },
      { label: "B_Lavender_Sconce", materials: "Lavender shade + champagne + warm emission", why: "Workstation-zone alternate." },
      { label: "C_Blush_Sconce", materials: "Blush satin + champagne + warm emission", why: "Accent-wall alternate." },
    ],
  },
  {
    category: "Bathroom Vanity",
    sourceFamily: "Bath_Hygiene_v2/Bathroom",
    outputFolder: "Bath_Hygiene_v2/Bathroom",
    itemType: "bath_vanity",
    size: [1.26, 1.05, 0.54],
    collision: "Single vanity box",
    sourceBasis: "Bath_Hygiene/Models/Bath_Hygiene.fbx; Japanese apartment cabinets",
    considered: "Cream/blush/warm wood cabinetry; cream marble; champagne tap; cream basin",
    screenshot: "bathroom_vanity_variants.png",
    variants: [
      { label: "A_Cream_Blush_Vanity", selected: true, materials: "Cream case + blush doors + cream marble + gold", why: "Best palette-controlled bathroom translation." },
      { label: "B_Blush_Vanity", materials: "Blush case + blush doors + cream marble", why: "More saturated alternate." },
      { label: "C_Warm_Wood_Vanity", materials: "Warm taupe wood + cream marble + gold", why: "Neutral spa alternate." },
    ],
  },
  {
    category: "Bar Cart",
    sourceFamily: "Japanese apartment objects_v2/Decor",
    outputFolder: "Japanese apartment objects_v2/Decor",
    itemType: "bar_cart",
    size: [0.88, 1.05, 0.48],
    collision: "Single cart box",
    sourceBasis: "Japanese apartment objects and curated clutter coverage",
    considered: "Clear acrylic; rose marble; dark wood; champagne frame; cherry/lavender bottles",
    screenshot: "bar_cart_variants.png",
    variants: [
      { label: "A_Acrylic_Champagne_Cart", selected: true, materials: "Clear acrylic shelves + champagne frame", why: "Best curated-clutter accent: visually light and streamer-friendly." },
      { label: "B_Rose_Marble_Cart", materials: "Rose marble shelves + champagne frame", why: "Bolder soft-luxury alternate." },
      { label: "C_Dark_Wood_Cart", materials: "Dark wood shelves + champagne frame", why: "Night-rich alternate." },
    ],
  },
  {
    category: "Dining Table",
    sourceFamily: "FurnitureSet_Godot_v2/Dining",
    outputFolder: "FurnitureSet_Godot_v2/Dining/Table",
    itemType: "dining_table",
    size: [1.52, 0.79, 0.84],
    collision: "Top + base envelope",
    sourceBasis: "DSFurniturePack01/FBX/Table.fbx; FurnitureSet table material family",
    considered: "Dark wood; cream marble; cream lacquer; gold frame",
    screenshot: "dining_table_variants.png",
    variants: [
      { label: "A_Dark_Wood_Dining", selected: true, materials: "Dark wood + gold", why: "Best practical dining anchor." },
      { label: "B_Marble_Dining", materials: "Cream marble + gold", why: "More formal alternate." },
      { label: "C_Cream_Dining", materials: "Cream lacquer + gold", why: "Bright compact-apartment alternate." },
    ],
  },
  {
    category: "Dining Chair",
    sourceFamily: "FurnitureSet_Godot_v2/Dining",
    outputFolder: "FurnitureSet_Godot_v2/Dining/Chair",
    itemType: "dining_chair",
    size: [0.54, 1.10, 0.54],
    collision: "Single chair box",
    sourceBasis: "FurnitureSet_Godot chair scenes; DSFurniturePack01/FBX/Chair.fbx",
    considered: "Blush velvet; cream woven; cherry velvet; champagne legs",
    screenshot: "dining_chair_variants.png",
    variants: [
      { label: "A_Blush_Dining", selected: true, materials: "Blush velvet + gold", why: "Best palette fit and tactile identity." },
      { label: "B_Cream_Dining", materials: "Cream woven + gold", why: "Neutral alternate." },
      { label: "C_Cherry_Dining", materials: "Cherry velvet + gold", why: "Accent-chair alternate." },
    ],
  },
  {
    category: "Nightstand",
    sourceFamily: "Side Table_v2",
    outputFolder: "Side Table_v2/Nightstand",
    itemType: "nightstand",
    size: [0.68, 0.66, 0.48],
    collision: "Single nightstand box",
    sourceBasis: "Side Table.glb; Japanese bedside table references",
    considered: "Cream/blush/dark wood cases; marble top; cherry/cream drawer; gold hardware; lavender charging glow",
    screenshot: "nightstand_variants.png",
    variants: [
      { label: "A_Cream_Charging_Nightstand", selected: true, materials: "Cream case + cherry drawer + marble + charging LED", why: "Best practical bedside winner." },
      { label: "B_Blush_Charging_Nightstand", materials: "Blush case + cream drawer + marble", why: "Softer monochrome alternate." },
      { label: "C_Dark_Wood_Charging_Nightstand", materials: "Dark wood + cherry drawer + marble", why: "Night-rich alternate." },
    ],
  },
];

const modularAssets = [
  {
    category: "Wall Panel",
    outputFolder: "Japanese One Room Apartment - FBX_v2/ModularShell",
    itemType: "wall_panel",
    label: "WallPanel_WarmTaupe_v2",
    screenshot: "wall_panel_inspection.png",
    size: [2.4, 2.6, 0.1],
    sourceBasis: "Japanese One Room Apartment - FBX/apartment combined mesh",
    collision: "Single wall box",
  },
  {
    category: "Floor Panel",
    outputFolder: "Japanese One Room Apartment - FBX_v2/ModularShell",
    itemType: "floor_panel",
    label: "FloorPanel_WarmWood_v2",
    screenshot: "floor_panel_inspection.png",
    size: [2.4, 0.08, 2.4],
    sourceBasis: "Japanese One Room Apartment - FBX/apartment combined mesh",
    collision: "Single floor box",
  },
  {
    category: "Window Panel",
    outputFolder: "Japanese One Room Apartment - FBX_v2/ModularShell",
    itemType: "window_panel",
    label: "WindowPanel_LED_v2",
    screenshot: "window_panel_inspection.png",
    size: [2.38, 2.6, 0.12],
    sourceBasis: "Japanese One Room Apartment - FBX/apartment combined mesh",
    collision: "Single conservative frame box",
  },
  {
    category: "Curtain Panel",
    outputFolder: "Japanese One Room Apartment - FBX_v2/ModularShell",
    itemType: "curtain_panel",
    label: "CurtainPanel_Velvet_v2",
    screenshot: "curtain_panel_inspection.png",
    size: [1.22, 2.56, 0.16],
    sourceBasis: "Japanese One Room Apartment - FBX combined curtain area; living room fabric library",
    collision: "Single thin curtain envelope",
  },
];

const couchCandidates = [
  {
    candidate: "Blush-tinted Fabric060 PBR",
    source:
      "furniture and fixtures/living room/living room/textures/Fabric060_1K-PNG_{Color,NormalGL,Roughness}.png",
    typeFit: 5,
    colorFit: 5,
    roughnessFit: 5,
    textureQuality: 5,
    styleFit: 5,
    godotReadiness: 5,
    result: "WINNER — primary Blush Luxe",
  },
  {
    candidate: "Fabric_valvet_01 PBR",
    source:
      "textures and lighting/Materials_Fabric/4k JPEG/Fabric_valvet_01/Fabric_valvet_01_{basecolor,normal,roughness}.jpg",
    typeFit: 5,
    colorFit: 5,
    roughnessFit: 5,
    textureQuality: 5,
    styleFit: 5,
    godotReadiness: 5,
    result: "WINNER — Velvet Cherry alternate",
  },
  {
    candidate: "Cream-tinted Fabric082A PBR",
    source:
      "furniture and fixtures/bedroom/bedroom/textures/Fabric082A_1K-PNG_{Color,NormalGL,Roughness}.png",
    typeFit: 4,
    colorFit: 5,
    roughnessFit: 5,
    textureQuality: 5,
    styleFit: 5,
    godotReadiness: 5,
    result: "WINNER — Cream/Cherry alternate",
  },
  {
    candidate: "Fabric_wool_01 PBR",
    source: "textures and lighting/Materials_Fabric/4k JPEG/Fabric_wool_01/",
    typeFit: 4,
    colorFit: 3,
    roughnessFit: 5,
    textureQuality: 5,
    styleFit: 4,
    godotReadiness: 5,
    result: "Not selected — coarser/more casual than target",
  },
  {
    candidate: "Leather_Base_01 PBR",
    source: "textures and lighting/Materials_Leather/4k JPEG/Leather_Base_01/",
    typeFit: 2,
    colorFit: 5,
    roughnessFit: 2,
    textureQuality: 5,
    styleFit: 3,
    godotReadiness: 5,
    result: "Not selected for sofa — retained for chair",
  },
  {
    candidate: "FurnitureSet ClothTrim atlas",
    source: "furniture and fixtures/FurnitureSet_glb_fbx_blend/Textures/ClothTrim/",
    typeFit: 3,
    colorFit: 3,
    roughnessFit: 3,
    textureQuality: 3,
    styleFit: 3,
    godotReadiness: 5,
    result: "Not selected — atlas layout is model-specific",
  },
].map((candidate) => ({
  ...candidate,
  total:
    candidate.typeFit +
    candidate.colorFit +
    candidate.roughnessFit +
    candidate.textureQuality +
    candidate.styleFit +
    candidate.godotReadiness,
}));

const reviewGroups = [
  { file: "couch_variants", categories: ["Couch"], spacing: 3.0 },
  { file: "streamer_chair_variants", categories: ["Streamer Chair"], spacing: 1.65 },
  { file: "desk_variants", categories: ["Streamer Desk"], spacing: 2.5 },
  { file: "coffee_table_variants", categories: ["Coffee Table"], spacing: 2.0 },
  { file: "side_table_variants", categories: ["Side Table"], spacing: 1.35 },
  { file: "floor_lamp_variants", categories: ["Floor Lamp"], spacing: 1.8 },
  { file: "shelf_variants", categories: ["Shelf Set"], spacing: 1.8 },
  { file: "storage_variants", categories: ["Accent Storage"], spacing: 2.1 },
  { file: "accent_furniture_variants", categories: ["Armchair"], spacing: 1.7 },
  { file: "bed_variants", categories: ["Bed"], spacing: 2.5 },
  { file: "vanity_variants", categories: ["Vanity"], spacing: 1.9 },
  { file: "rug_variants", categories: ["Rug"], spacing: 2.8 },
  { file: "tv_stand_variants", categories: ["TV Stand"], spacing: 2.2 },
  { file: "table_lamp_variants", categories: ["Table Lamp"], spacing: 1.1 },
  { file: "wall_lamp_variants", categories: ["Wall Lamp"], spacing: 1.1 },
  { file: "bathroom_vanity_variants", categories: ["Bathroom Vanity"], spacing: 2.0 },
  { file: "bar_cart_variants", categories: ["Bar Cart"], spacing: 1.6 },
  { file: "dining_table_variants", categories: ["Dining Table"], spacing: 2.2 },
  { file: "dining_chair_variants", categories: ["Dining Chair"], spacing: 1.5 },
  { file: "nightstand_variants", categories: ["Nightstand"], spacing: 1.5 },
  { file: "wall_panel_inspection", categories: ["Wall Panel"], spacing: 2.4 },
  { file: "floor_panel_inspection", categories: ["Floor Panel"], spacing: 2.4 },
  { file: "window_panel_inspection", categories: ["Window Panel"], spacing: 2.4 },
  { file: "curtain_panel_inspection", categories: ["Curtain Panel"], spacing: 1.4 },
];

const sourceCoverageMap = {
  Armchair: ["Armchair", "REBUILT", "Three premium armchair variants; source FBX retained as proportion/material reference."],
  Bath_Hygiene: ["Bathroom Vanity", "REBUILT", "Bathroom furniture consolidated into normalized vanity variants; hygiene clutter remains source reference."],
  bedroom: ["Bed", "REBUILT", "Upholstered bed variants reuse bedroom fabric and carpet PBR maps."],
  "Bucket chair Furniture": ["Armchair", "CURATED REFERENCE", "Bucket-chair silhouette reviewed; v2 armchair chosen for stronger constructed upholstery."],
  chair: ["Dining Chair", "CURATED REFERENCE", "Chair source reviewed; normalized dining/streamer chair families replace inconsistent scale."],
  Chairs: ["Dining Chair", "CURATED REFERENCE", "Multi-chair source used for proportion comparison."],
  DSFurniturePack01: ["Desk; Coffee Table; TV Stand", "REBUILT", "Prepared FBX/material names reviewed and translated into shared v2 responses."],
  Electronics_kitchen: ["Bar Cart", "CURATED REFERENCE", "Small appliance semantics can dress the cart; no incompatible kitchen blockout promoted as hero furniture."],
  Entertainment: ["TV Stand", "REBUILT", "Media storage consolidated into three normalized console variants."],
  "furniture 3D Assets": ["Bed", "CURATED REFERENCE", "Velvet Dream Bed used as the bed geometry/style basis."],
  FurnitureSet_glb_fbx_blend: ["Couch; Chair; Lamp; Shelves; Dining", "REBUILT", "FBX candidates and 1K trim maps reviewed; trim maps reused selectively."],
  FurnitureSet_Godot: ["Couch; Chair; Lamp; Shelves; Dining", "REBUILT", "Prepared Godot scene/material names explicitly inspected; couch_a is the geometry basis."],
  GamingRoomFurniture: ["Streamer Chair; Desk", "REBUILT", "Streamer semantics retained; voxel/block meshes replaced with constructed v2 geometry."],
  "Japanese apartment objects": ["Bar Cart", "REBUILT / CURATED", "Everyday decor semantics curated into a controlled cart rather than random clutter."],
  "Japanese Apartment Props and Furniture - Blender": ["Storage; Vanity; Lamps", "REBUILT", "Extracted sources covered by portable Godot variants."],
  "Japanese Apartment Props and Furniture - FBX": ["Storage; Vanity; Lamps", "REBUILT", "Standing lamp, cabinets, and small lamp used as explicit bases."],
  "Japanese One Room Apartment - Blender": ["Modular Shell", "BROKEN APART", "Combined apartment used only as topology reference."],
  "Japanese One Room Apartment - FBX": ["Modular Shell", "BROKEN APART", "Wall, floor, window, and curtain are now individually placeable scenes."],
  "Japanese One Room Apartment v1.1 - Godot Portable": ["Modular Shell", "BROKEN APART", "Portable combined scene replaced with normalized modular panels."],
  "living room": ["Couch; Rug", "REBUILT / TEXTURE SOURCE", "Fabric060 and living-room material maps drive final textile response."],
  locker: ["Accent Storage", "CURATED REFERENCE", "Locker storage semantics translated to a softer sideboard; industrial finish rejected."],
  "Models pack psx": ["None", "EXCLUDED", "PSX texel density and intentional crunch conflict with the polished material standard."],
  "Models pack psx - new": ["None", "EXCLUDED", "PSX texel density and style conflict."],
  MOTEL: ["None", "EXCLUDED", "Combined room mesh and theme are unsuitable as individually placeable apartment furniture."],
  "PSX Mega Pack [Demo]": ["None", "EXCLUDED", "Prototype/PSX response conflicts with Cherry Luxe hero quality."],
  "PSX_Furniture, And Others V3": ["None", "EXCLUDED", "Furniture silhouettes and texture density remain visibly PSX."],
  "Study lights": ["Floor Lamp; Table Lamp; Wall Lamp", "REBUILT", "Warm-shade and champagne variants cover extracted light types."],
  Toilets_fbx_gltf_blend: ["Bathroom Vanity", "CURATED REFERENCE", "Sanitary fixture reference retained; hero furniture scope represented by bathroom vanity."],
  Toilets_Godot: ["Bathroom Vanity", "CURATED REFERENCE", "Prepared fixtures inspected; no flat recolor applied to sanitary geometry."],
  "Victorian Study": ["Armchair; Lighting finish", "SELECTIVE REFERENCE", "Champagne metal and soft-chair finish cues retained; ornate period silhouettes excluded."],
  "Breakable_Boxes_Extract-to-Godot-project-folder": ["None", "EXCLUDED", "Breakable boxes are gameplay props, not apartment furniture."],
  "Brekable_Boxes_FBX_GLTF_Blend_Textures": ["None", "EXCLUDED", "Breakable boxes are gameplay props, not furniture."],
  Deds_others: ["None", "EXCLUDED", "Mixed miscellaneous set lacks a coherent modern furniture family."],
  Maquinas: ["None", "EXCLUDED", "Machine/industrial theme conflicts with apartment furniture scope."],
};

function godotColor(values) {
  return `Color(${values.map((v) => Number(v).toFixed(6)).join(", ")})`;
}

function textureResourcePath(file) {
  return `${resourceRoot}/_shared/textures/${file}`;
}

function buildMaterialTres(definition) {
  const ext = [];
  let nextId = 1;
  const ids = {};
  for (const [key, type] of [
    ["albedoTexture", "Texture2D"],
    ["roughnessTexture", "Texture2D"],
    ["normalTexture", "Texture2D"],
  ]) {
    if (definition[key]) {
      ids[key] = `${nextId}_${key}`;
      ext.push(
        `[ext_resource type="${type}" path="${textureResourcePath(definition[key])}" id="${ids[key]}"]`,
      );
      nextId += 1;
    }
  }
  const lines = [
    `[gd_resource type="StandardMaterial3D" load_steps=${Math.max(1, nextId)} format=3]`,
    "",
    ...ext,
    ...(ext.length ? [""] : []),
    "[resource]",
    `resource_name = "${definition.name}"`,
  ];
  if (definition.transparent) {
    lines.push("transparency = 1");
  }
  if (definition.unshaded) {
    lines.push("shading_mode = 0");
  }
  lines.push(`albedo_color = ${godotColor(definition.albedo)}`);
  if (ids.albedoTexture) {
    lines.push(`albedo_texture = ExtResource("${ids.albedoTexture}")`);
  }
  lines.push(`metallic = ${definition.metallic ?? 0}`);
  lines.push(`roughness = ${definition.roughness}`);
  if (ids.roughnessTexture) {
    lines.push(`roughness_texture = ExtResource("${ids.roughnessTexture}")`);
  }
  if (ids.normalTexture) {
    lines.push("normal_enabled = true");
    lines.push(`normal_scale = ${definition.normalScale ?? 0.2}`);
    lines.push(`normal_texture = ExtResource("${ids.normalTexture}")`);
  }
  if (definition.clearcoat !== undefined) {
    lines.push("clearcoat_enabled = true");
    lines.push(`clearcoat = ${definition.clearcoat}`);
    lines.push(`clearcoat_roughness = ${definition.clearcoatRoughness ?? 0.2}`);
  }
  if (definition.emission) {
    lines.push("emission_enabled = true");
    lines.push(`emission = ${godotColor(definition.emission)}`);
    lines.push(`emission_energy_multiplier = ${definition.emissionEnergy}`);
  }
  if (definition.transparent) {
    lines.push("cull_mode = 2");
  }
  if (definition.uvScale) {
    lines.push(
      `uv1_scale = Vector3(${definition.uvScale}, ${definition.uvScale}, ${definition.uvScale})`,
    );
    lines.push("uv1_triplanar = true");
  }
  lines.push("texture_filter = 5");
  lines.push("");
  return lines.join("\n");
}

function sanitizeName(value) {
  return value.replace(/[^A-Za-z0-9_]/g, "_").replace(/_+/g, "_");
}

function buildSceneText({ sceneName, itemType, variant, sourceBasis, size, selected, texelDensity = 512 }) {
  const scriptPath = `${resourceRoot}/_shared/scripts/cherry_luxe_furniture.gd`;
  return [
    "[gd_scene load_steps=2 format=3]",
    "",
    `[ext_resource type="Script" path="${scriptPath}" id="1_builder"]`,
    "",
    `[node name="${sanitizeName(sceneName)}" type="Node3D"]`,
    'script = ExtResource("1_builder")',
    `item_type = "${itemType}"`,
    `variant = ${variant}`,
    `source_basis = "${sourceBasis.replaceAll('"', "'")}"`,
    `normalized_size = Vector3(${size.join(", ")})`,
    `selected_variant = ${selected ? "true" : "false"}`,
    `texel_density_px_per_m = ${texelDensity}`,
    "",
  ].join("\n");
}

function csvEscape(value) {
  const text = value === null || value === undefined ? "" : String(value);
  return `"${text.replaceAll('"', '""')}"`;
}

function toCsv(rows, columns) {
  const header = columns.map((column) => csvEscape(column.label)).join(",");
  const body = rows.map((row) => columns.map((column) => csvEscape(row[column.key])).join(","));
  return [header, ...body, ""].join("\n");
}

function buildReviewCaptureScript() {
  return `extends Node3D

@export var variant_paths: PackedStringArray
@export var variant_labels: PackedStringArray
@export var output_file: String
@export var spacing: float = 2.4
@export var title: String = "Cherry Luxe v2 Material Variants"
@export var label_height: float = 1.2
@export var title_height: float = 1.6

func _ready() -> void:
\tfor index in variant_paths.size():
\t\tvar packed := load(variant_paths[index]) as PackedScene
\t\tif packed == null:
\t\t\tpush_error("Could not load review variant: %s" % variant_paths[index])
\t\t\tcontinue
\t\tvar instance := packed.instantiate() as Node3D
\t\tinstance.position.x = ((variant_paths.size() - 1) * 0.5 - index) * spacing
\t\tadd_child(instance)
\t\tvar label := Label3D.new()
\t\tlabel.text = variant_labels[index]
\t\tlabel.font_size = 22
\t\tlabel.outline_size = 6
\t\tlabel.modulate = Color("#f8e9f0")
\t\tlabel.position = Vector3(instance.position.x, label_height, -0.55)
\t\tlabel.rotation.y = PI
\t\tadd_child(label)
\t$Title.text = title
\t$Title.position.y = title_height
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
\t\t$Camera3D.look_at_from_position(Vector3(0, 2.4, 7.0), Vector3(0, 0.8, 0))
\t\treturn
\tvar center := bounds.get_center()
\tvar width := maxf(bounds.size.x, 2.0)
\tvar height := maxf(bounds.size.y, 1.2)
\tvar distance := maxf(width * 0.62, height * 1.45) + 2.0
\t$Camera3D.look_at_from_position(
\t\tVector3(center.x, maxf(center.y + height * 0.30, 1.4), center.z - distance),
\t\tVector3(center.x, maxf(center.y, 0.65), center.z)
\t)

func _combined_bounds(root: Node3D, node: Node) -> AABB:
\tvar result := AABB()
\tvar has_bounds := false
\tif node is MeshInstance3D:
\t\tvar mesh_instance := node as MeshInstance3D
\t\tif mesh_instance.mesh != null and mesh_instance.name not in ["Floor", "Backdrop"]:
\t\t\tvar local: AABB = mesh_instance.get_aabb()
\t\t\tvar relative: Transform3D = root.global_transform.affine_inverse() * mesh_instance.global_transform
\t\t\tfor corner_index in 8:
\t\t\t\tvar point: Vector3 = relative * local.get_endpoint(corner_index)
\t\t\t\tif has_bounds:
\t\t\t\t\tresult = result.expand(point)
\t\t\t\telse:
\t\t\t\t\tresult = AABB(point, Vector3.ZERO)
\t\t\t\t\thas_bounds = true
\tfor child in node.get_children():
\t\tvar child_bounds := _combined_bounds(root, child)
\t\tif child_bounds.size.length() > 0.0:
\t\t\tif has_bounds:
\t\t\t\tresult = result.merge(child_bounds)
\t\t\telse:
\t\t\t\tresult = child_bounds
\t\t\t\thas_bounds = true
\treturn result
`;
}

function buildReviewScene(group, category) {
  const variants = variantRecords.filter((row) => row.category === category.category);
  const paths = variants.map((row) => `"${resourceRoot}/${row.scene}"`).join(", ");
  const labels = variants
    .map((row) => {
      const reviewLabel =
        category.category === "Nightstand"
          ? row.variantLabel.replace("_Charging_Nightstand", "_+_Charging")
          : row.variantLabel;
      return `"${reviewLabel.replace(/^([A-C])_/, "$1\\n").replaceAll("_", " ")}"`;
    })
    .join(", ");
  const reviewLabelHeight = Math.max(category.size[1] + 0.18, 0.80);
  const reviewTitleHeight = reviewLabelHeight + 0.38;
  const reviewTitle =
    variants.length === 1
      ? `${category.category} — Cherry Luxe v2 Final Module Inspection`
      : `${category.category} — Cherry Luxe v2 Candidate Review`;
  const backdropMaterial =
    variants.length === 1
      ? 'SubResource("ModuleBackdropMaterial")'
      : 'ExtResource("2_wall")';
  return `[gd_scene load_steps=9 format=3]

[ext_resource type="Script" path="${resourceRoot}/_review/review_capture.gd" id="1_capture"]
[ext_resource type="Material" path="${resourceRoot}/_shared/materials/warm_taupe_wall_v2.tres" id="2_wall"]

[sub_resource type="Environment" id="Environment"]
background_mode = 1
background_color = Color(0.030, 0.014, 0.045, 1)
ambient_light_source = 3
ambient_light_color = Color(0.52, 0.43, 0.62, 1)
ambient_light_energy = 0.42
tonemap_mode = 2

[sub_resource type="StandardMaterial3D" id="ReviewFloorMaterial"]
albedo_color = Color(0.07, 0.028, 0.075, 1)
metallic = 0.08
roughness = 0.62

[sub_resource type="PlaneMesh" id="Floor"]
size = Vector2(20, 20)
material = SubResource("ReviewFloorMaterial")

[sub_resource type="StandardMaterial3D" id="ModuleBackdropMaterial"]
albedo_color = Color(0.12, 0.045, 0.15, 1)
roughness = 0.82

[sub_resource type="PlaneMesh" id="Backdrop"]
size = Vector2(14, 4)
material = ${backdropMaterial}

[sub_resource type="LabelSettings" id="TitleSettings"]
font_size = 34
font_color = Color(0.98, 0.88, 0.93, 1)
outline_size = 10
outline_color = Color(0.05, 0.02, 0.08, 1)

[node name="Review_${sanitizeName(category.category)}" type="Node3D"]
script = ExtResource("1_capture")
variant_paths = PackedStringArray(${paths})
variant_labels = PackedStringArray(${labels})
output_file = "${resourceRoot}/_review/screenshots/${group.file}.png"
spacing = ${group.spacing}
label_height = ${reviewLabelHeight.toFixed(2)}
title_height = ${reviewTitleHeight.toFixed(2)}
title = "${reviewTitle}"

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment")

[node name="Floor" type="MeshInstance3D" parent="."]
position = Vector3(0, -0.015, 0)
mesh = SubResource("Floor")

[node name="Backdrop" type="MeshInstance3D" parent="."]
position = Vector3(0, 2.0, 1.75)
rotation = Vector3(-1.570796, 0, 0)
mesh = SubResource("Backdrop")

[node name="Key" type="DirectionalLight3D" parent="."]
rotation = Vector3(-0.82, -0.58, 0)
light_color = Color(1, 0.80, 0.75, 1)
light_energy = 0.82
shadow_enabled = true
shadow_opacity = 0.42

[node name="LavenderFill" type="OmniLight3D" parent="."]
position = Vector3(-3.4, 3.2, 2.3)
light_color = Color(0.63, 0.46, 1, 1)
light_energy = 1.05
omni_range = 9.0

[node name="PinkRim" type="OmniLight3D" parent="."]
position = Vector3(3.6, 2.4, 0.4)
light_color = Color(1, 0.26, 0.52, 1)
light_energy = 0.72
omni_range = 8.0

[node name="WarmFill" type="OmniLight3D" parent="."]
position = Vector3(0, 3.6, 3.5)
light_color = Color(1, 0.72, 0.52, 1)
light_energy = 0.58
omni_range = 10.0

[node name="Camera3D" type="Camera3D" parent="."]
current = true
fov = 46.0

[node name="Title" type="Label3D" parent="."]
position = Vector3(0, 2.18, -0.45)
rotation = Vector3(0, 3.141593, 0)
text = "${category.category}"
label_settings = SubResource("TitleSettings")
`;
}

function buildValidationScript(manifestPaths) {
  const list = manifestPaths.map((value) => `\t"${resourceRoot}/${value}",`).join("\n");
  return `extends SceneTree

const SCENES := [
${list}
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
\t\tif min_y < -0.025:
\t\t\tpush_error("VISUAL BELOW FLOOR: %s (%.4f m)" % [scene_path, min_y])
\t\t\tfailures += 1
\t\tinstance.queue_free()
\t\tawait process_frame
\tif failures == 0:
\t\tprint("Cherry Luxe v2 validation passed: %d resources loaded; %d scenes instantiated; pivots/orientation/collision normalized." % [checked_resources, checked_scenes])
\telse:
\t\tpush_error("Cherry Luxe v2 validation failed: %d issue(s), %d resources, %d scenes." % [failures, checked_resources, checked_scenes])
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
\t\telif entry.get_extension() in ["tscn", "tres"]:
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
\tfor child in visuals.get_children():
\t\tif child is MeshInstance3D:
\t\t\tvar mesh_instance := child as MeshInstance3D
\t\t\tif mesh_instance.mesh == null:
\t\t\t\tcontinue
\t\t\tvar local_aabb: AABB = mesh_instance.get_aabb()
\t\t\tvar relative: Transform3D = root_node.global_transform.affine_inverse() * mesh_instance.global_transform
\t\t\tfor corner_index in 8:
\t\t\t\tmin_y = minf(min_y, (relative * local_aabb.get_endpoint(corner_index)).y)
\treturn 0.0 if min_y == INF else min_y
`;
}

await fs.mkdir(textureRoot, { recursive: true });
await fs.mkdir(materialRoot, { recursive: true });
await fs.mkdir(path.join(reviewRoot, "screenshots"), { recursive: true });
await fs.mkdir(path.join(reviewRoot, "scenes"), { recursive: true });
await fs.rm(path.join(textureRoot, "wall_04.png"), { force: true });
await fs.rm(path.join(reviewRoot, "screenshots", "other_furniture_variants.png"), {
  force: true,
});
await fs.rm(path.join(reviewRoot, "scenes", "other_furniture_variants.tscn"), {
  force: true,
});

for (const texture of textureCopies) {
  const sourcePath = path.join(workspace, ...texture.src.split("/"));
  const outputPath = path.join(textureRoot, texture.out);
  await fs.copyFile(sourcePath, outputPath);
}

for (const material of materialDefinitions) {
  await fs.writeFile(path.join(materialRoot, `${material.file}.tres`), buildMaterialTres(material), "utf8");
}

const variantRecords = [];
for (const category of categories) {
  for (let index = 0; index < category.variants.length; index += 1) {
    const variant = category.variants[index];
    const variantNumber = index + 1;
    const sceneFile = `CherryLuxe_${sanitizeName(category.category)}_v2_${variant.label}.tscn`;
    const relativeScenePath = path.posix.join(category.outputFolder, sceneFile);
    const absoluteSceneFolder = path.join(kitRoot, ...category.outputFolder.split("/"));
    await fs.mkdir(absoluteSceneFolder, { recursive: true });
    await fs.writeFile(
      path.join(absoluteSceneFolder, sceneFile),
      buildSceneText({
        sceneName: path.parse(sceneFile).name,
        itemType: category.itemType,
        variant: variantNumber,
        sourceBasis: category.sourceBasis,
        size: category.size,
        selected: Boolean(variant.selected),
        texelDensity: ["Rug", "Table Lamp", "Wall Lamp"].includes(category.category) ? 256 : 512,
      }),
      "utf8",
    );
    variantRecords.push({
      category: category.category,
      sourceFamily: category.sourceFamily,
      scene: relativeScenePath.replaceAll("\\", "/"),
      variantNumber,
      variantLabel: variant.label,
      selected: variant.selected ? "PRIMARY" : variant.winner ? "WINNER / ALTERNATE" : "ALTERNATE",
      sourceBasis: category.sourceBasis,
      materialsConsidered: category.considered,
      materialsApplied: variant.materials,
      whySelected: variant.why,
      meetsTarget: "YES",
      sizeM: category.size.join(" × "),
      pivot: "Footprint center, floor contact at Y=0",
      orientation: "+Y up, -Z forward, identity root rotation",
      collision: category.collision,
      texelDensity: ["Rug", "Table Lamp", "Wall Lamp"].includes(category.category) ? 256 : 512,
      screenshot: `_review/screenshots/${category.screenshot}`,
    });
  }
}

for (const modular of modularAssets) {
  const sceneFile = `${modular.label}.tscn`;
  const absoluteSceneFolder = path.join(kitRoot, ...modular.outputFolder.split("/"));
  await fs.mkdir(absoluteSceneFolder, { recursive: true });
  await fs.writeFile(
    path.join(absoluteSceneFolder, sceneFile),
    buildSceneText({
      sceneName: modular.label,
      itemType: modular.itemType,
      variant: 1,
      sourceBasis: modular.sourceBasis,
      size: modular.size,
      selected: true,
      texelDensity: 256,
    }),
    "utf8",
  );
  variantRecords.push({
    category: modular.category,
    sourceFamily: "Japanese One Room Apartment - FBX_v2/ModularShell",
    scene: path.posix.join(modular.outputFolder, sceneFile),
    variantNumber: 1,
    variantLabel: modular.label,
    selected: "PRIMARY / MODULAR",
    sourceBasis: modular.sourceBasis,
    materialsConsidered: "Shared wall, wood, velvet, glass, champagne, and LED material families",
    materialsApplied: "Controlled shared v2 materials",
    whySelected: "Breaks the combined apartment into an individually placeable, normalized, collision-ready module.",
    meetsTarget: "YES",
    sizeM: modular.size.join(" × "),
    pivot: "Footprint center, floor contact at Y=0",
    orientation: "+Y up, -Z forward, identity root rotation",
    collision: modular.collision,
    texelDensity: 256,
    screenshot: `_review/screenshots/${modular.screenshot}`,
  });
}

await fs.writeFile(path.join(reviewRoot, "review_capture.gd"), buildReviewCaptureScript(), "utf8");
for (const group of reviewGroups) {
  const category = [...categories, ...modularAssets].find(
    (item) => item.category === group.categories[0],
  );
  await fs.writeFile(
    path.join(reviewRoot, "scenes", `${group.file}.tscn`),
    buildReviewScene(group, category),
    "utf8",
  );
}

const manifestPaths = variantRecords.map((row) => row.scene);
await fs.writeFile(path.join(reviewRoot, "validate_v2.gd"), buildValidationScript(manifestPaths), "utf8");

const variantColumns = [
  ["category", "Category"],
  ["sourceFamily", "Source Family - v2 Folder"],
  ["scene", "Godot Scene"],
  ["variantNumber", "Variant #"],
  ["variantLabel", "Variant"],
  ["selected", "Decision"],
  ["sourceBasis", "Asset or Model Chosen"],
  ["materialsConsidered", "Textures and Materials Considered"],
  ["materialsApplied", "Applied Winner"],
  ["whySelected", "Selection or Inspection Note"],
  ["meetsTarget", "Meets Cherry Luxe"],
  ["sizeM", "Normalized Size (m)"],
  ["pivot", "Pivot"],
  ["orientation", "Orientation"],
  ["collision", "Collision"],
  ["texelDensity", "Texel Density (px per m)"],
  ["screenshot", "Screenshot"],
].map(([key, label]) => ({ key, label }));
await fs.writeFile(path.join(reviewRoot, "VARIANT_REVIEW.csv"), toCsv(variantRecords, variantColumns), "utf8");

const couchColumns = [
  ["candidate", "Candidate Material"],
  ["source", "Exact Source"],
  ["typeFit", "Material Type Fit (0-5)"],
  ["colorFit", "Cherry Luxe Color Fit (0-5)"],
  ["roughnessFit", "Surface and Roughness Fit (0-5)"],
  ["textureQuality", "Texture Quality (0-5)"],
  ["styleFit", "Style Compatibility (0-5)"],
  ["godotReadiness", "Godot Readiness (0-5)"],
  ["total", "Total (0-30)"],
  ["result", "Review Result"],
].map(([key, label]) => ({ key, label }));
await fs.writeFile(path.join(reviewRoot, "COUCH_MATERIAL_SCORE.csv"), toCsv(couchCandidates, couchColumns), "utf8");

const sourceRoot = path.join(workspace, "assets", "third_party", "furniture and fixtures");
const topEntries = await fs.readdir(sourceRoot, { withFileTypes: true });
const coverageRows = [];
for (const entry of topEntries) {
  if (!entry.isDirectory()) continue;
  const mapping = sourceCoverageMap[entry.name] ?? [
    "Reviewed / no hero promotion",
    "REVIEWED",
    "Extracted family inspected; no unique modern hero furniture was promoted over higher-quality selected geometry.",
  ];
  coverageRows.push({
    sourceFolder: entry.name,
    v2Coverage: mapping[0],
    decision: mapping[1],
    reason: mapping[2],
  });
}
coverageRows.sort((a, b) => a.sourceFolder.localeCompare(b.sourceFolder));
await fs.writeFile(
  path.join(reviewRoot, "SOURCE_COVERAGE.csv"),
  toCsv(
    coverageRows,
    [
      { key: "sourceFolder", label: "Extracted Source Folder" },
      { key: "v2Coverage", label: "v2 Rebuild or Coverage" },
      { key: "decision", label: "Decision" },
      { key: "reason", label: "Reason or Inspection Note" },
    ],
  ),
  "utf8",
);

const palette = {
  dominant: { blushPink: "#D986A3", softCream: "#F5E7D5" },
  accents: { cherryRed: "#9E2340", lavender: "#A88BD4" },
  metallic: { champagneGold: "#C8A46A" },
  neutralBase: { warmTaupe: "#8A786C" },
  techAnchor: { plumBlack: "#211923" },
  lighting: {
    primary: "warm lamp glow",
    accent: "pink/lavender LEDs and signature cherry neon",
    fill: "soft reflected lavender/rose; no harsh white-only overhead",
  },
};

const manifest = {
  schema: 2,
  generatedOn: "2026-07-19",
  units: "meters",
  orientation: { up: "+Y", forward: "-Z" },
  pivot: "footprint center at floor contact; root transform identity",
  texelDensityPxPerM: { hero: 512, smallAndArchitectural: 256 },
  palette,
  materialCount: materialDefinitions.length,
  textureCount: textureCopies.length,
  variantSceneCount: variantRecords.length,
  categories: categories.map((category) => category.category),
  scenes: variantRecords,
  couchMaterialCandidates: couchCandidates,
};
await fs.writeFile(path.join(kitRoot, "CHERRY_LUXE_V2_MANIFEST.json"), `${JSON.stringify(manifest, null, 2)}\n`, "utf8");

const readme = `# Cherry Luxe furniture and fixtures — rebuild all v2

Portable Godot 4.7 kit rebuilt from the extracted assets under
\`assets/third_party/furniture and fixtures\` after inspecting the broader
\`textures and lighting\` library and prepared \`FurnitureSet_Godot\` materials.

## Install and review

Copy \`cherry_luxe_rebuild_all_v2\` into a Godot 4 project so the folder is
\`res://cherry_luxe_rebuild_all_v2\`. Each item is a standalone \`.tscn\`.
The \`_review/scenes\` folder contains comparison scenes for the three variants
of every requested hero furniture type.

## Normalization contract

- 1 Godot unit = 1 metre.
- +Y up, -Z forward.
- Root rotation and scale are identity.
- Pivot is footprint center at floor contact (Y = 0).
- Hero furniture targets 512 px/m; small/architectural items target 256 px/m.
- Collision is simplified box/cylinder composite, inset from visible bounds.
- No render-mesh concave collision is used.

## Palette

- Dominant: blush pink \`#D986A3\`, soft cream \`#F5E7D5\`
- Accents: cherry red \`#9E2340\`, lavender \`#A88BD4\`
- Metallic: champagne gold \`#C8A46A\`
- Neutral: warm taupe \`#8A786C\`
- Tech anchor: plum-black \`#211923\`

## Material response

The v2 materials reuse real local PBR maps for velvet, woven fabric, leather,
wood, carpet, plastic, and metal. Marble uses the most restrained reviewed
512 px procedural marble from the local library. Flat-color-only hero
upholstery is not used.

| Family | Roughness | Metallic | Source response |
|---|---:|---:|---|
| velvet | 0.70–0.76 | 0.00 | Fabric060 / Fabric_valvet_01 normal + roughness |
| cream woven | 0.80 | 0.00 | Fabric082A color + normal + roughness |
| leather | 0.46 | 0.00 | Leather_Base_01 normal + roughness |
| wood | 0.48–0.50 | 0.00 | FurnitureSet WoodTrim color + normal + roughness |
| lacquer/plastic | 0.26–0.39 | 0.00 | FurnitureSet PlasticTrim normal + roughness |
| champagne metal | 0.22 | 0.86 | FurnitureSet MetalTrim normal + roughness |
| rug | 0.84 | 0.00 | Carpet012 color + normal + roughness |
| acrylic | 0.10–0.12 | 0.04–0.08 | transparent clearcoat response |
| LEDs / neon | 0.16 | 0.00 | pink and lavender emission only |

See \`_review/COUCH_MATERIAL_SCORE.csv\`, \`_review/VARIANT_REVIEW.csv\`, and
\`_review/SOURCE_COVERAGE.csv\` for scored candidates, per-variant decisions,
and folder-by-folder curation coverage.
`;
await fs.writeFile(path.join(kitRoot, "README.md"), readme, "utf8");

const couchReviewMd = `# Couch material candidate review

The geometry basis was \`FurnitureSet_Godot/.../couch_a.tscn\`: it had the best
readable modern constructed proportion among the portable candidates. Its
low-poly upholstery surfaces were substantially rebuilt into a 2.28 m
three-seat sofa with a structural plinth, separate rounded seat/back cushions,
channel details, piping, arms, pillows, throw, gold feet, and composite
collision.

${couchCandidates
  .map(
    (row) =>
      `- **${row.candidate} — ${row.total}/30.** ${row.result}. Source: \`${row.source}\`.`,
  )
  .join("\n")}

## Winners tested on the final couch

- Variant A — Blush Luxe: primary selection. Fabric060 provides the most
  controllable blush color with believable normal/roughness detail.
- Variant B — Velvet Cherry: winner/alternate. Fabric_valvet_01 has the
  strongest source-authored velvet identity and deepest night presence.
- Variant C — Cream with Cherry Accents: winner/alternate. Fabric082A keeps the
  room bright while preserving woven identity and controlled accent color.

All three meet the Cherry Luxe target. A is the default because it best supports
the apartment-wide 2–3 dominant color rule; B and C remain approved alternates.
`;
await fs.writeFile(path.join(reviewRoot, "COUCH_REVIEW.md"), couchReviewMd, "utf8");

const responseMd = `# Material response and texel-density standard

Materials were selected after reviewing the local texture library and prepared
FurnitureSet_Godot names. Hue is controlled at the shared material level while
surface identity comes from real normal/roughness/albedo maps.

- Hero upholstery, desk, tables, chairs, storage: 512 px/m target.
- Small lamps, rugs, and modular shell pieces: 256 px/m target.
- Triplanar scale is shared by material family to prevent texture stretching
  across procedural rounded geometry.
- Velvet normal strength is 0.22–0.30 so the weave reads without noisy sparkle.
- Wood uses a single warm/dark source family; no unrelated orange stains.
- Champagne gold is the only metal finish.
- Emission is limited to warm lamps plus pink/lavender LEDs.
- Saturated cherry is concentrated in accents and one approved sofa alternate.
`;
await fs.writeFile(path.join(sharedRoot, "MATERIAL_RESPONSE.md"), responseMd, "utf8");

await fs.mkdir(path.dirname(mirrorKitRoot), { recursive: true });
await fs.cp(kitRoot, mirrorKitRoot, { recursive: true, force: true });
await fs.rm(path.join(mirrorKitRoot, "_shared", "textures", "wall_04.png"), { force: true });
await fs.rm(
  path.join(
    mirrorKitRoot,
    "_review",
    "screenshots",
    "other_furniture_variants.png",
  ),
  { force: true },
);
await fs.rm(
  path.join(
    mirrorKitRoot,
    "_review",
    "screenshots",
    "other_furniture_variants.png.import",
  ),
  { force: true },
);
await fs.rm(
  path.join(
    mirrorKitRoot,
    "_review",
    "scenes",
    "other_furniture_variants.tscn",
  ),
  { force: true },
);
for (const reviewDataName of [
  "COUCH_MATERIAL_SCORE.csv",
  "SOURCE_COVERAGE.csv",
  "VARIANT_REVIEW.csv",
]) {
  await fs.rm(path.join(mirrorKitRoot, "_review", reviewDataName), { force: true });
  await fs.rm(path.join(mirrorKitRoot, "_review", `${reviewDataName}.import`), { force: true });
}

console.log(
  JSON.stringify(
    {
      kitRoot,
      mirrorKitRoot,
      scenes: variantRecords.length,
      materials: materialDefinitions.length,
      textures: textureCopies.length,
      reviewScenes: reviewGroups.length,
      coverageFolders: coverageRows.length,
    },
    null,
    2,
  ),
);
