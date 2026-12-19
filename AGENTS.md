# Instructions for coding agents (Claude Code, Codex, Cursor and others)

You are helping a brand that sells on Blinkit, Zepto or Swiggy Instamart find stockouts, see who has to fix each one, see which ads are spending on empty shelves, and check next week what was fixed. Follow these steps in order. Ask the user whenever a step says to.

## 0. Install and prove it works

```bash
./run.sh            # creates .venv, installs the engine (vendor-operator v0.2.0), runs the loop on simulated data
```

It must end with "tamper caught". If it does not, stop and show the user the error. From here on the command is `.venv/bin/shelfguard`.

## 1. Get the brand's exports (the user does this, you cannot)

There is no API. You cannot log in to a seller portal, and you must not ask for the user's password or try to scrape the consumer apps. Ask the user to download these reports from their seller portal (Blinkit Seller Hub, Zepto's brand portal, Instamart's vendor portal) or from their distributor, and put them in one folder, for example `exports/week1/`:

| File | Needs | Required? |
|---|---|---|
| `inventory.csv` | date or hour, store (dark store) id, SKU id, units on hand, units sold | yes |
| `stores.csv` | store id, city | yes |
| `skus.csv` | SKU id, selling price; optional trade price and unit cost (unlocks the margin view) | yes |
| `purchase_orders.csv` | PO id, SKU id, city, qty ordered, qty delivered | yes |
| `campaigns.csv` | campaign id, SKU id, city, daily budget, active | for the ads check |
| `listings.csv` | SKU id, city, active | optional |

Report names differ by platform and change often. Do not guess menu paths: ask the user what reports they can download, then read the column headers yourself. Store-level (dark-store) inventory matters most; if the user only has city-level data, say the store-level causes will be weaker.

The exact column names and sample files are in the engine: after step 0, see `.venv/lib/python3*/site-packages/` or https://github.com/karnrajsinghchauhan/vendor-operator/tree/master/templates/sample_export.

## 2. Map their column names

Portal headers will not match ours. Write `mapping.json` with, per file, `our_column: "Their Header"`:

```json
{
  "inventory": {"period": "Date", "store_id": "Store ID", "sku_id": "Item Code", "units_on_hand": "SOH", "units_sold": "Units Sold"},
  "purchase_orders": {"po_id": "PO Number", "qty_ordered": "Ordered Qty", "qty_delivered": "GRN Qty"}
}
```

Show the user your mapping before running. If a required column has no match, ask; never invent data.

## 3. Run week 1

```bash
.venv/bin/shelfguard analyze exports/week1 --brand "BRAND" --mapping mapping.json \
  --ledger brand.jsonl --html week1.html --report week1.md
```

Daily exports: add `--periods-per-day 1 --window 3`. Hourly exports: the defaults are right.

If it errors with a missing column or a bad value, fix the mapping or ask the user. Do not edit their CSVs.

## 4. Explain the result

Open `week1.md` and tell the user, in plain words:
- the total found and the top stockouts, each with its cause, owner and next step;
- which ad campaigns to pause and in which city. These are suggestions only: nothing is sent to any ad platform. The user makes the change in their ad dashboard;
- any data-quality warning (stale data makes every ad action draft-only).

Say clearly that the rupee figures are modelled from their exports, not measured.

## 5. Next week: what was fixed

When the user has the next export in `exports/week2/`:

```bash
.venv/bin/shelfguard recheck exports/week2 --ledger brand.jsonl --brand "BRAND" --mapping mapping.json --html week2.html
.venv/bin/shelfguard verify brand.jsonl     # exit 0 = no figure has been edited
```

## Rules

- Never commit the brand's exports, mapping or ledger to a public repo. They are the brand's data. `exports/` and `*.jsonl` are already in `.gitignore`.
- Never claim money was saved. "Found" is modelled; "resolved" means the SKU is back in stock, not that the brand's action caused it.
- Not affiliated with Blinkit, Zepto, Swiggy Instamart or any analytics vendor.
