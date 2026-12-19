# Brand OS for Blinkit

**An agent that works for the brands on Blinkit: it finds the stockout, names who has to fix it, holds the ads, and proves the fix.**

I built this for Blinkit. It runs today, on simulated brand data. With Seller Hub data it would run for every brand on the platform.

— Karn Raj Singh Chauhan, GTM strategy for quick commerce

## What it did today (one simulated brand, 4 cities, 24 dark stores, 8 SKUs)

```
./run.sh
```

| Step | What the agent did | Result |
|---|---|---|
| 1. Detect | Read the brand's export, found every SKU-city that went out of stock, priced the loss | **4 stockouts, ₹1,30,790 at risk in 1 day** |
| 2. Route | Gave each one a cause and an owner | Demand spike → demand planning. PO 40% filled → distributor. Listing off → catalogue. Dark store dry → platform KAM |
| 3. Act | Paused ad spend only in the city that ran out, as a draft for a human to approve | **₹21,500 a day** of ad budget flagged as pointed at empty shelves; pause drafted |
| 4. Prove | Read the next week's export and checked which fixes actually happened | **3 of 4 fixed, ₹70,986 a day back**. 1 still open: ₹38,304 |
| 5. Trust | Sealed every figure in a hash-chained ledger, then edited one number | Edit caught: the ledger fails verification |

Every figure above comes from `run.sh`. Nothing is typed in by hand.

## Why Blinkit should own this

- **Scale:** ₹20,940 Cr of orders in Q2 FY27 through 2,751 dark stores, heading to 3,500+ by March 2027. At that scale, every 1% of shelf that sits empty is about ₹840 Cr a year (Q2 × 4 × 1%).
- **Nobody has it yet:** brands buy dashboards from third parties. Zepto sells Atom, a paid analytics product. No platform gives brands an agent that acts for them.
- **It fits what Blinkit has said:** it wants to be the platform brands grow on, not a competitor to them. An agent that fixes brands' shelves is that, at a scale no single brand can reach.
- **It sells ads:** a brand whose ads stop when stock is gone, and resume when it's back, trusts the ad product more and spends more.

The 3-page plan, with the six agents and a 90-day rollout: [`docs/brief.pdf`](docs/brief.pdf).

## How it works

`run.sh` installs the engine, [vendor-operator](https://github.com/karnrajsinghchauhan/vendor-operator) v0.2.0 (MIT, 124 tests), and runs its loop:

```
shelfguard demo     -> week-1 statement: stockouts, cause, owner, ₹, ad actions (dry run)
next_week.py        -> week-2 export with one stockout left unfixed
shelfguard recheck  -> what was actually fixed, sealed after the claim
shelfguard verify   -> is the ledger intact?
```

Needs Python 3.11+ and git. First run takes about a minute.

## What is not proven yet

- Simulated data only. It has not run on a real brand's export or on Blinkit's own data.
- Recovery is modelled (assumes each loss would have continued). A hard claim needs a holdout or a before/after comparison.
- Ad actions are drafts. Nothing is sent to any ad platform.

## Not affiliated

Independent work from public information. Not affiliated with or endorsed by Blinkit, Eternal or Zepto. Figures: Eternal Q2 FY27 results as reported in the press (October 2026); Zepto's draft IPO filing (June 2026).
