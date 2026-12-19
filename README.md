# qcommhack

**An open-source agent for brands on Blinkit, Zepto and Instamart. It finds the stockout, names who has to fix it, flags the ads spending on an empty shelf, and checks next week what was fixed.**

Point your coding agent at this repo and say *"set up qcommhack on my exports"*. It follows [`AGENTS.md`](AGENTS.md).

— Karn Raj Singh Chauhan, GTM strategy for quick commerce

## What it did on one brand (simulated: 4 cities, 24 dark stores, 8 SKUs)

```
./run.sh
```

| Step | What the agent did | Result |
|---|---|---|
| 1. Detect | Read the brand's export, found every SKU-city that went out of stock, priced the loss | **4 stockouts, ₹1,30,790 at risk in 1 day** |
| 2. Route | Gave each one a cause and an owner | Demand spike → demand planning. PO 40% filled → distributor. Listing off → catalogue. Dark store dry → platform KAM |
| 3. Act | Drafted an ad pause only in the city that ran out, for a person to approve | **₹21,500 a day** of ad budget flagged as pointed at empty shelves |
| 4. Prove | Read the next week's export and checked which fixes actually happened | **3 of 4 fixed, ₹70,986 a day back**. 1 still open: ₹38,304 |
| 5. Trust | Sealed every figure in a hash-chained ledger, then edited one number | Edit caught: the ledger fails verification |

Every figure comes from `run.sh`. Nothing is typed in by hand.

## Use it on your own brand

1. `./run.sh` to install and check it works (Python 3.11+ and git; about a minute).
2. Download your inventory, PO, SKU and campaign reports from your seller portal into `exports/week1/`.
3. Ask your coding agent to follow [`AGENTS.md`](AGENTS.md): it maps your column names, runs the analysis and explains the result.
4. Next week, drop the new export in `exports/week2/` and ask for the recheck.

## Why this matters for quick commerce

- Blinkit alone ran ₹20,940 Cr of orders in Q2 FY27 through 2,751 dark stores. At that scale every 1% of shelf left empty is about ₹840 Cr a year.
- Each dark store runs out on its own, and city averages hide it. Ads keep spending where there is nothing to sell.
- Brands get dashboards. Nobody gives them an agent that routes each stockout to the team that can fix it and checks the fix.

The 3-page plan for a platform-scale version: [`docs/brief.pdf`](docs/brief.pdf).

## What it can't do

- **Fetch data.** There is no portal API. You download the exports; the agent does the rest.
- **Change ads.** Ad actions are suggestions. Nothing is sent to any ad platform.
- **Track the market.** No share of search, competitor prices or rival brands.
- **Claim proven results.** It has run on simulated data only. Recovery is modelled (assumes each loss would have continued); a hard claim needs a holdout or before/after comparison.

## How it works

`run.sh` installs the engine, [vendor-operator](https://github.com/karnrajsinghchauhan/vendor-operator) v0.2.0 (MIT, 124 tests):

```
shelfguard demo / analyze  -> statement: stockouts, cause, owner, ₹, ad actions (dry run)
shelfguard recheck         -> what was actually fixed, sealed after the claim
shelfguard verify          -> is the ledger intact?
```

## Not affiliated

Independent work. Not affiliated with or endorsed by Blinkit, Eternal, Zepto, Swiggy Instamart or any analytics vendor. Blinkit figures: Eternal Q2 FY27 results as reported in the press (October 2026).
