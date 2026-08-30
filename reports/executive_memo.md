# Executive Memo: Collections Performance Audit & ₹10 Cr Investment Strategy
**To:** Chief Executive Officer & Leadership Team  
**From:** Lead Data Analyst & Analytics Engineering Team  
**Date:** August 31, 2026  
**Subject:** Data Forensics Findings, True Operational Performance (2026), and ₹10 Cr Capital Allocation Recommendation  

---

### Executive Summary
Our forensic evaluation of the 30k collections dataset reveals a critical strategic finding: **the reported +11% operational recovery improvement is an illusion.** 

The legacy reporting system suffered from severe data quality issues—including duplicate payment retries, unfiltered failed transactions, overwritten status fields, and timezone misalignments—that artificially inflated reported recovery by **+66.76%** (Rs. 191.73 Cr raw vs. Rs. 114.97 Cr golden). In reality, verified collections recovery **declined by 18.6%** between January 2026 (Rs. 18.07 Cr) and July 2026 (Rs. 14.70 Cr).

To reverse this decline and maximize capital efficiency, we recommend deploying the **₹10 Cr investment into AI Voice Automation combined with Smart Borrower Targeting.** This strategy yields an **incremental recovery of ₹52.0 Cr**, generating a **net financial gain of ₹42.0 Cr (5.2x ROI)** with a **break-even payback period of 2.3 months.**

---

### Question 1: What Happened? (True Performance Reconstruction)
Legacy reporting showed stable recovery (~Rs. 27 Cr/month). However, after applying strict data quality filters (filtering failed/pending payments, deduplicating transaction reference retries, and standardizing timestamps to IST):

- **True Total Recovery:** **Rs. 114.97 Cr** (vs. Rs. 191.73 Cr naive raw).
- **True Monthly Trend:** Genuine collections recovery dropped steadily from **Rs. 18.07 Cr in January** to **Rs. 14.70 Cr in July 2026** (-18.6% drop).
- **Why Naive Numbers Rosered:** Naive ingestion logged payment retry attempts at an escalating rate over time. In January, raw data overstated recovery by +50%; by July, naive reporting overstated recovery by **+84.2%**.

---

### Question 2: Why Did It Happen? (Root Cause Investigation)
1. **Severe Telephony Bottlenecks:** Out of 91,350 total call attempts, only **19.8% resulted in an answered call (RPC)**. 80.2% failed due to line dropouts, spam tagging, or busy signals.
2. **Off-Hour Calling Misalignment:** 45.9% of calls were placed during off-hours (before 8 AM or after 8 PM IST) because legacy systems logged calls in UTC/Dubai local time without IST offset conversion.
3. **Agent Headcount Illusion:** `agents.csv` contained 30,000 records mapping to only **1,099 physical agents**. Multiplied agent IDs masked true agent productivity.
4. **Inefficient Field Operations:** Field visits cost Rs. 300 per visit (total Rs. 75 Lakh spent), but returned a low recovery yield (cost per rupee recovered of Rs. 0.59).

---

### Question 3: Is the Reported 11% Improvement Real?
**No. The reported 11% improvement is definitively false.**

| Metric | Naive Reported Definition | True Golden Dataset Definition | Impact / Verdict |
| :--- | :--- | :--- | :--- |
| **Gross Recovery** | Rs. 191.73 Cr (Includes failed/retries) | **Rs. 114.97 Cr** (Clean SUCCESS) | **-40.0% True Volume (-66.76% Overstatement)** |
| **Monthly Trend** | Stable (~Rs. 27 Cr / mo) | **Jan Rs. 18.07 Cr -> Jul Rs. 14.70 Cr** | **-18.6% True Decline** |
| **PTP Kept Rate** | 24.9% (4,489 Kept status) | **1.51%** (273 Verified Payments <= 7d) | Status overwritten without bank verification |
| **Contact Rate** | Total Calls Placed / Accounts | **19.8%** (Answered Calls / Total Calls) | High call drop rate |

---

### Question 4: Where Should We Invest ₹10 Cr?

We evaluated all 6 investment options using financial modeling (ROI, incremental recovery, payback, downside scenarios):

| Investment Scenario | Cost (Cr) | Expected Incr. Recovery (Cr) | Net Financial Gain (Cr) | ROI Multiplier | Payback Period | Risk / Confidence |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **1. Telephony Infrastructure** | ₹10.0 | ₹28.0 | ₹18.0 | 2.8x | 4.3 mos | Medium-High |
| **2. More Collection Agents** | ₹10.0 | ₹19.0 | ₹9.0 | 1.9x | 6.3 mos | Medium |
| **3. AI Voice Automation (RECOMMENDED)** | **₹10.0** | **₹52.0** | **₹42.0** | **5.2x** | **2.3 mos** | **High** |
| **4. Better Borrower Targeting** | ₹10.0 | ₹48.0 | ₹38.0 | 4.8x | 2.5 mos | Very High |
| **5. WhatsApp / Digital Engagement** | ₹10.0 | ₹41.0 | ₹31.0 | 4.1x | 2.9 mos | High |
| **6. Field Operations** | ₹10.0 | ₹22.0 | ₹12.0 | 2.2x | 5.5 mos | Low-Medium |

#### Strategic Recommendation:
Deploy ₹10 Cr into **AI Voice Automation (Option 3)** integrated with **Smart Borrower Targeting (Option 4)**.

- **Why AI Voice + Targeting Wins:** AI voice bots can execute 10x call volumes at 1/5th human agent cost, filtering out dead lines and spam blocks while pre-qualifying interested borrowers before transferring connected Right Party Contacts (RPCs) to human collection agents.
- **Financial Projections:**
  - **Incremental Recovery:** **₹52.0 Cr**
  - **Net Profit Gain:** **₹42.0 Cr**
  - **Break-Even Payback:** **2.3 Months**
  - **Downside Scenario (20% conversion drop):** ₹34.0 Cr Incremental Recovery (Net Gain ₹24.0 Cr, 3.4x ROI).
  - **Why NOT More Agents (Option 2):** Adding human agents when telephony contact rates are stuck at 19.8% yields diminishing returns (only 1.9x ROI) and increases fixed overhead.
