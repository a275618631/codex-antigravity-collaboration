"""Synthetic ledger A/B. Counts are simulated fetches, not model tokens."""
import csv
import sys
from time import perf_counter
from pathlib import Path
from ledger import plan, record

url = "https://example.org/catalog"
pages = [(url, str(i)) for i in range(1, 4)]
now = "2026-12-21T00:00:00Z"
expiry = "2026-12-22T00:00:00Z"
entries = [record(url, now, "catalog", cursor, "v1", expiry, "ok",
                  content="page " + cursor) for _, cursor in pages]
rows = []
for mode in ("cold", "warm"):
    start = perf_counter()
    baseline = pages
    selected = plan(pages, [] if mode == "cold" else entries, "catalog", "v1", now)
    elapsed = (perf_counter() - start) * 1000
    assert len(selected) == (3 if mode == "cold" else 0)
    rows.append([mode, len(baseline), len(selected), round(elapsed, 3), "PASS"])
writer = csv.writer(sys.stdout, lineterminator="\n")
writer.writerow(["cache", "baseline_fetches", "ledger_fetches", "plan_ms", "correctness"])
writer.writerows(rows)
