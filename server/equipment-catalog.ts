// Equipment catalog with industry-standard lifespans and climate adjustments

export interface EquipmentDefinition {
  type: string;
  displayName: string;
  category: 'critical' | 'moderate' | 'non-critical';
  defaultLifespanYears: number; // Conservative/average/generous based on category
  lifespanRange: { min: number; max: number };
  climateAdjustment: {
    cold: number; // Years to subtract in cold climates (negative = shorter life)
    hot: number; // Years to subtract in hot climates
  };
  description: string;
}

// Roof material specific configurations
export interface RoofMaterialConfig {
  type: 'asphalt_shingles' | 'flat_rubber' | 'metal';
  displayName: string;
  defaultLifespanYears: number;
  lifespanRange: { min: number; max: number };
  climateAdjustment: { cold: number; hot: number };
  description: string;
}

export const ROOF_MATERIALS: Record<string, RoofMaterialConfig> = {
  asphalt_shingles: {
    type: 'asphalt_shingles',
    displayName: 'Asphalt Shingles',
    defaultLifespanYears: 20,
    lifespanRange: { min: 15, max: 30 },
    climateAdjustment: { cold: -2, hot: -2 },
    description: '3-tab and architectural shingles - most common residential roofing'
  },
  flat_rubber: {
    type: 'flat_rubber',
    displayName: 'Flat/TPO/EPDM Rubber',
    defaultLifespanYears: 30,
    lifespanRange: { min: 20, max: 40 },
    climateAdjustment: { cold: -2, hot: -1 },
    description: 'Rubber membrane roofing for flat or low-slope roofs'
  },
  metal: {
    type: 'metal',
    displayName: 'Metal Roofing',
    defaultLifespanYears: 50,
    lifespanRange: { min: 40, max: 70 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Standing seam or metal panels - longest lasting option'
  }
};

// Cold climate states (shorter roof life, harder on equipment)
export const COLD_CLIMATE_STATES = ['AK', 'MN', 'ND', 'SD', 'WI', 'MI', 'ME', 'VT', 'NH', 'NY', 'MT', 'WY'];

// Hot climate states (harder on HVAC, faster wear)
export const HOT_CLIMATE_STATES = ['AZ', 'NM', 'TX', 'FL', 'LA', 'MS', 'AL', 'GA', 'SC'];

export const EQUIPMENT_CATALOG: EquipmentDefinition[] = [
  // CRITICAL - Property damage risk, use conservative lifespans
  {
    type: 'roof',
    displayName: 'Roof',
    category: 'critical',
    defaultLifespanYears: 20, // Defaults to asphalt shingles
    lifespanRange: { min: 15, max: 70 }, // Range covers all roof types
    climateAdjustment: { cold: -2, hot: -2 },
    description: 'Roof system - failures can cause water damage (select material for accurate estimates)',
  },
  {
    type: 'water_heater',
    displayName: 'Water Heater',
    category: 'critical',
    defaultLifespanYears: 8,
    lifespanRange: { min: 8, max: 12 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Failures can cause flooding and water damage',
  },
  {
    type: 'boiler',
    displayName: 'Boiler',
    category: 'critical',
    defaultLifespanYears: 8,
    lifespanRange: { min: 8, max: 12 },
    climateAdjustment: { cold: -1, hot: 0 },
    description: 'Critical heating system - failures can cause property damage in winter',
  },
  {
    type: 'septic_tank',
    displayName: 'Septic Tank',
    category: 'critical',
    defaultLifespanYears: 20,
    lifespanRange: { min: 20, max: 30 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Requires yearly maintenance - failures can be catastrophic',
  },

  // MODERATE - Frustrating but not catastrophic, use average lifespans
  {
    type: 'hvac',
    displayName: 'HVAC System',
    category: 'moderate',
    defaultLifespanYears: 17,
    lifespanRange: { min: 15, max: 20 },
    climateAdjustment: { cold: -1, hot: -2 },
    description: 'Central air conditioning and heating system',
  },
  {
    type: 'furnace',
    displayName: 'Furnace',
    category: 'moderate',
    defaultLifespanYears: 18,
    lifespanRange: { min: 15, max: 20 },
    climateAdjustment: { cold: -1, hot: 0 },
    description: 'Heating system - important for tenant comfort',
  },
  {
    type: 'water_softener',
    displayName: 'Water Softener',
    category: 'moderate',
    defaultLifespanYears: 12,
    lifespanRange: { min: 10, max: 15 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Water treatment system',
  },

  // NON-CRITICAL - Inconvenient only, use generous lifespans
  {
    type: 'refrigerator',
    displayName: 'Refrigerator',
    category: 'non-critical',
    defaultLifespanYears: 14,
    lifespanRange: { min: 10, max: 14 },
    climateAdjustment: { cold: 0, hot: -1 },
    description: 'Kitchen appliance - easily replaced',
  },
  {
    type: 'dishwasher',
    displayName: 'Dishwasher',
    category: 'non-critical',
    defaultLifespanYears: 10,
    lifespanRange: { min: 9, max: 10 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Kitchen appliance',
  },
  {
    type: 'microwave',
    displayName: 'Microwave',
    category: 'non-critical',
    defaultLifespanYears: 10,
    lifespanRange: { min: 8, max: 10 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Kitchen appliance',
  },
  {
    type: 'oven',
    displayName: 'Oven/Range',
    category: 'non-critical',
    defaultLifespanYears: 15,
    lifespanRange: { min: 13, max: 15 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Cooking appliance',
  },
  {
    type: 'washer',
    displayName: 'Washing Machine',
    category: 'non-critical',
    defaultLifespanYears: 12,
    lifespanRange: { min: 10, max: 12 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Laundry appliance',
  },
  {
    type: 'dryer',
    displayName: 'Dryer',
    category: 'non-critical',
    defaultLifespanYears: 12,
    lifespanRange: { min: 10, max: 12 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Laundry appliance',
  },
  {
    type: 'garbage_disposal',
    displayName: 'Garbage Disposal',
    category: 'non-critical',
    defaultLifespanYears: 12,
    lifespanRange: { min: 10, max: 12 },
    climateAdjustment: { cold: 0, hot: 0 },
    description: 'Kitchen waste disposal',
  },
];

/**
 * Get equipment definition by type
 */
export function getEquipmentDefinition(type: string): EquipmentDefinition | undefined {
  return EQUIPMENT_CATALOG.find(eq => eq.type === type);
}

/**
 * Get roof material configuration
 */
export function getRoofMaterialConfig(roofMaterial?: string): RoofMaterialConfig {
  return ROOF_MATERIALS[roofMaterial || 'asphalt_shingles'] || ROOF_MATERIALS.asphalt_shingles;
}

/**
 * Get lifespan range for equipment (handles roof materials)
 */
export function getLifespanRange(equipmentType: string, roofMaterial?: string): { min: number; max: number } {
  if (equipmentType === 'roof' && roofMaterial) {
    const config = getRoofMaterialConfig(roofMaterial);
    return config.lifespanRange;
  }
  
  const definition = getEquipmentDefinition(equipmentType);
  return definition?.lifespanRange || { min: 10, max: 20 };
}

/**
 * Calculate adjusted lifespan based on climate
 */
export function calculateAdjustedLifespan(
  equipmentType: string,
  propertyState: string,
  useClimateAdjustment: boolean = true,
  roofMaterial?: string
): number {
  let definition: { defaultLifespanYears: number; climateAdjustment: { cold: number; hot: number } };
  
  // Use roof material config if this is a roof
  if (equipmentType === 'roof' && roofMaterial) {
    definition = getRoofMaterialConfig(roofMaterial);
  } else {
    const equipDef = getEquipmentDefinition(equipmentType);
    if (!equipDef) return 10; // Default fallback
    definition = equipDef;
  }

  let lifespan = definition.defaultLifespanYears;

  if (useClimateAdjustment) {
    if (COLD_CLIMATE_STATES.includes(propertyState.toUpperCase())) {
      lifespan += definition.climateAdjustment.cold;
    } else if (HOT_CLIMATE_STATES.includes(propertyState.toUpperCase())) {
      lifespan += definition.climateAdjustment.hot;
    }
  }

  return Math.max(lifespan, 1); // Never return 0 or negative
}

/**
 * Calculate when equipment should be replaced
 */
export function calculateReplacementYear(
  installYear: number,
  equipmentType: string,
  propertyState: string,
  customLifespanYears?: number,
  useClimateAdjustment: boolean = true,
  roofMaterial?: string
): number {
  const lifespan = customLifespanYears || calculateAdjustedLifespan(equipmentType, propertyState, useClimateAdjustment, roofMaterial);
  return installYear + lifespan;
}
