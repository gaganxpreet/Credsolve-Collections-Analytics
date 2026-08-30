import os
import glob
import sqlite3
import pandas as pd
import numpy as np

# Define directories
BASE_DIR = r'c:\Users\GAGANPREET SIBGH\Downloads\Credsolve Data analyst project'
RAW_DIR = os.path.join(BASE_DIR, 'collections_30k_dataset (1)')
GOLDEN_DIR = os.path.join(BASE_DIR, 'golden_dataset')

os.makedirs(GOLDEN_DIR, exist_ok=True)
db_path = os.path.join(GOLDEN_DIR, 'collections_golden.db')

print("=== BUILDING GOLDEN DATASET & AUDIT WATERFALL ===")

# 1. PAYMENTS CLEANING
raw_pay = pd.read_csv(os.path.join(RAW_DIR, 'payments.csv'))
pay_total_raw = len(raw_pay)
pay_raw_amt = raw_pay['amount'].sum()

# Reject non-success
pay_success = raw_pay[raw_pay['payment_status'] == 'SUCCESS'].copy()
pay_non_success_count = pay_total_raw - len(pay_success)
pay_non_success_amt = raw_pay[raw_pay['payment_status'] != 'SUCCESS']['amount'].sum()

# Reject duplicate payment_id
pay_dedup_id = pay_success.drop_duplicates(subset=['payment_id'], keep='first').copy()
pay_dup_id_count = len(pay_success) - len(pay_dedup_id)
pay_dup_id_amt = pay_success[pay_success.duplicated(subset=['payment_id'], keep='first')]['amount'].sum()

# Reject duplicate payment_reference
pay_dedup_ref = pay_dedup_id.sort_values('event_at').drop_duplicates(subset=['payment_reference'], keep='first').copy()
pay_dup_ref_count = len(pay_dedup_id) - len(pay_dedup_ref)
pay_dup_ref_amt = pay_dedup_id[pay_dedup_id.duplicated(subset=['payment_reference'], keep='first')]['amount'].sum()

clean_payments = pay_dedup_ref.copy()
clean_payments['event_at_dt'] = pd.to_datetime(clean_payments['event_at'])
clean_payments['month'] = clean_payments['event_at_dt'].dt.to_period('M').astype(str)

print(f"Payments Waterfall:")
print(f"  Raw: {pay_total_raw} rows | Rs. {pay_raw_amt:,.2f}")
print(f"  Rejected Non-SUCCESS: {pay_non_success_count} rows | Rs. {pay_non_success_amt:,.2f}")
print(f"  Rejected Duplicate payment_id: {pay_dup_id_count} rows | Rs. {pay_dup_id_amt:,.2f}")
print(f"  Rejected Duplicate payment_reference: {pay_dup_ref_count} rows | Rs. {pay_dup_ref_amt:,.2f}")
print(f"  Golden Payments: {len(clean_payments)} rows | Rs. {clean_payments['amount'].sum():,.2f}")

# Save clean_payments
clean_payments.to_csv(os.path.join(GOLDEN_DIR, 'clean_payments.csv'), index=False)

# 2. AGENTS DEDUPLICATION
raw_agents = pd.read_csv(os.path.join(RAW_DIR, 'agents.csv'))
clean_agents = raw_agents.sort_values('updated_at', ascending=False).drop_duplicates(subset=['employee_code'], keep='first').copy()
clean_agents.to_csv(os.path.join(GOLDEN_DIR, 'clean_agents.csv'), index=False)
print(f"\nAgents Deduplication: {len(raw_agents)} raw rows -> {len(clean_agents)} clean unique agents.")

# 3. CALLS TIMEZONE STANDARDIZATION
raw_calls = pd.read_csv(os.path.join(RAW_DIR, 'calls.csv'))
calls_dt = pd.to_datetime(raw_calls['event_at'])
calls_ist = calls_dt.copy()
calls_ist.loc[raw_calls['timezone'] == 'UTC'] += pd.Timedelta(hours=5, minutes=30)
calls_ist.loc[raw_calls['timezone'] == 'Asia/Dubai'] += pd.Timedelta(hours=1, minutes=30)

clean_calls = raw_calls.copy()
clean_calls['event_at_ist'] = calls_ist
clean_calls['call_hour_ist'] = calls_ist.dt.hour
clean_calls['call_date_ist'] = calls_ist.dt.date
clean_calls['month_ist'] = calls_ist.dt.to_period('M').astype(str)
clean_calls['is_off_hour'] = (clean_calls['call_hour_ist'] < 8) | (clean_calls['call_hour_ist'] > 20)
clean_calls.to_csv(os.path.join(GOLDEN_DIR, 'clean_calls.csv'), index=False)
print(f"Calls Timezone Standardized: {len(clean_calls)} rows converted to IST (Asia/Kolkata).")

# 4. ACCOUNTS & BORROWERS
raw_accs = pd.read_csv(os.path.join(RAW_DIR, 'accounts.csv'))
raw_borrowers = pd.read_csv(os.path.join(RAW_DIR, 'borrowers.csv'))
clean_borrowers = raw_borrowers.drop_duplicates(subset=['borrower_id'], keep='first').copy()

clean_accs = raw_accs.drop_duplicates(subset=['account_id'], keep='first').copy()
clean_accs['opened_at_dt'] = pd.to_datetime(clean_accs['opened_at'])
clean_accs.to_csv(os.path.join(GOLDEN_DIR, 'clean_accounts.csv'), index=False)
clean_borrowers.to_csv(os.path.join(GOLDEN_DIR, 'clean_borrowers.csv'), index=False)

# 5. VERIFIED PROMISES TO PAY
raw_ptps = pd.read_csv(os.path.join(RAW_DIR, 'promises_to_pay.csv'))
raw_ptps['event_at_dt'] = pd.to_datetime(raw_ptps['event_at'])

# Vectorized verification against clean_payments within 7 days
merged_ptp = pd.merge_asof(
    clean_payments.sort_values('event_at_dt'),
    raw_ptps.sort_values('event_at_dt'),
    by='account_id',
    left_on='event_at_dt',
    right_on='event_at_dt',
    direction='backward',
    tolerance=pd.Timedelta(days=7),
    suffixes=('_pay', '_ptp')
)

verified_ptp_ids = set(merged_ptp['ptp_id'].dropna().unique())
clean_ptps = raw_ptps.copy()
clean_ptps['is_verified_kept'] = clean_ptps['ptp_id'].isin(verified_ptp_ids)
clean_ptps['clean_status'] = np.where(clean_ptps['is_verified_kept'], 'KEPT_VERIFIED', 'UNKEPT_OR_OPEN')
clean_ptps.to_csv(os.path.join(GOLDEN_DIR, 'verified_ptps.csv'), index=False)

print(f"PTP Verification: {len(raw_ptps)} PTPs total | Naive Reported Kept: {(raw_ptps['status']=='KEPT').sum()} | True Verified Kept: {clean_ptps['is_verified_kept'].sum()}")

# 6. EXPORT TO SQLITE DATABASE
conn = sqlite3.connect(db_path)
clean_payments.to_sql('clean_payments', conn, if_exists='replace', index=False)
clean_agents.to_sql('clean_agents', conn, if_exists='replace', index=False)
clean_calls.to_sql('clean_calls', conn, if_exists='replace', index=False)
clean_accs.to_sql('clean_accounts', conn, if_exists='replace', index=False)
clean_borrowers.to_sql('clean_borrowers', conn, if_exists='replace', index=False)
clean_ptps.to_sql('verified_ptps', conn, if_exists='replace', index=False)

# Copy other raw tables to SQLite for completeness
for t_name in ['campaigns', 'daily_targeting', 'call_dispositions', 'call_attempts', 'whatsapp_events', 'sms_events', 'field_visits', 'vendor_telephony', 'complaints', 'account_status_history']:
    t_df = pd.read_csv(os.path.join(RAW_DIR, f'{t_name}.csv'))
    t_df.to_sql(t_name, conn, if_exists='replace', index=False)

conn.close()
print(f"SQLite Golden Database created successfully at: {db_path}")
