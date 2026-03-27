import fs from 'node:fs';
import path from 'node:path';

export interface Laundromat {
  Id: string;
  BusinessName: string;
  Slug: string;
  StreetAddress: string;
  City: string;
  State: string;
  ZipCode: string;
  Latitude: number;
  Longitude: number;
  Phone: string | null;
  Website: string | null;
  Is24Hours: boolean;
  HasCardPayment: boolean;
  HasDogWash: boolean;
  HasWaterVending: boolean;
  MachineCount: number;
  CapacityRating: string;
  Amenities: string[];
  GoogleRating: number | null;
  ReviewCount: number;
  IsClaimed: boolean;
  SubscriptionTier: string;
  DateAdded: string;
  LastUpdated: string;
  VerifiedDate: string;
  DataSource: string;
  OsmNodeId: number | null;
}

/**
 * Loads and merges all JSON data files from the project /data directory.
 * Deduplicates by OsmNodeId or Id.
 */
export function getAllLaundromats(): Laundromat[] {
  // Use process.cwd() to get project root (C:\Users\BAAAMN\Projects\thelaundrydirectory\src)
  // Data is one level up in ../data
  const dataDir = path.join(process.cwd(), '..', 'data');
  
  if (!fs.existsSync(dataDir)) {
    console.warn(`Data directory not found at ${dataDir}`);
    return [];
  }

  const files = fs.readdirSync(dataDir).filter(f => f.endsWith('.json'));
  const allData: Laundromat[] = [];
  const seenIds = new Set<string | number>();

  for (const file of files) {
    try {
      const filePath = path.join(dataDir, file);
      let content = fs.readFileSync(filePath, 'utf-8');
      
      // Strip UTF-8 BOM if present (common in PowerShell-generated files)
      if (content.charCodeAt(0) === 0xFEFF) {
        content = content.slice(1);
      }

      const data = JSON.parse(content) as Laundromat[];

      for (const item of data) {
        // Simple deduplication
        const uniqueId = item.OsmNodeId || item.Id;
        if (!seenIds.has(uniqueId)) {
          allData.push(item);
          seenIds.add(uniqueId);
        }
      }
    } catch (error) {
      console.error(`Error parsing ${file}:`, error);
    }
  }

  return allData;
}

/**
 * Groups laundromats by city for programmatic city index pages.
 */
export function getLaundromatsByCity() {
  const all = getAllLaundromats();
  const grouped: Record<string, Laundromat[]> = {};

  all.forEach(item => {
    const city = item.City.toLowerCase().replace(/\s+/g, '-');
    if (!grouped[city]) {
      grouped[city] = [];
    }
    grouped[city].push(item);
  });

  return grouped;
}
