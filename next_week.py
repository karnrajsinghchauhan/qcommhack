"""Make next week's export: every stockout fixed except one (default sku1), so recheck has something to measure."""
import sys
from dataclasses import replace

from vendor_operator.ingest import export_csv, load_csv
from vendor_operator.models import Listing

src, dst = sys.argv[1], sys.argv[2]
still_broken = sys.argv[3] if len(sys.argv) > 3 else "sku1"

ds = load_csv(src)
snaps = tuple(s if s.sku_id == still_broken else replace(s, units_on_hand=max(s.units_on_hand, 20)) for s in ds.snapshots)
listings = tuple(l if l.sku_id == still_broken else Listing(l.sku_id, l.city, True) for l in ds.listings)
export_csv(replace(ds, snapshots=snaps, listings=listings), dst)
