# Salli — native app (Flutter)

This is the native rebuild of the Salli money manager. It signs in to **the same cloud account** as the Salli web app/APK, so both apps show the same data. Keep using the current Salli app until this one has every section.

## Get the APK (no installation needed)
1. Create a **new** GitHub repository (for example `Salli-Flutter`) and upload everything in this folder.
2. Open the **Actions** tab → **Build Salli native APK**. It runs automatically after each upload (or press *Run workflow*).
3. When it turns green, open the run → **Artifacts** → download **Salli-native-apk** and install it.
   It installs as **"Salli Native"** next to your current Salli app (different app ID: `com.salli.salli_flutter`).

If a build turns red: open the failed step, copy the red error lines (or screenshot them) and send them to Claude to fix.

## 2.7.0 (this version)
- **iPhone bottom gap fixed:** the tab bar now reaches the bottom of the screen (the empty strip under it is gone). Android is unchanged.
- **Swipe back on iPhone:** in every style, slide from the left edge of the screen to go back to the previous page, like other iPhone apps.
- **Any currency:** the currency list now has every world currency (155), with a **search box** (type a code like `ISK` or a name like `peso`); your own currencies are listed first. New users choose their **main currency** on the first-time profile page (it suggests the phone's region currency) instead of starting in LKR. The suggested "my currencies" for new users are now their own currency + USD + EUR. Nothing changes for existing data.
- **Glass → Apple Liquid Glass:** clear glass cards with a bright specular rim and top highlight, a floating glass tab bar (content scrolls underneath), a coral-tinted glass + button, a brighter glass lens on the selected tab, rounder sheets and dialogs, and a soft colourful backdrop.
- No features or functions were changed.

## 2.6.0
- **iPhone app (IPA):** the build file now has a third, separate job **"ios"** that builds the real iPhone app on a Mac at GitHub and saves it as **Salli-iPhone-ipa** (inside: `Salli.ipa`). The APK and web jobs are unchanged and can't be stopped by it.
  - **Get it:** Actions → the latest run → when the **ios** job is green (about 10–20 min) → **Artifacts → Salli-iPhone-ipa** → unzip → `Salli.ipa`.
  - **Install it (Sideloadly, free, needs a Windows PC or Mac once):** install Sideloadly → connect the iPhone by cable (trust the computer) → drag `Salli.ipa` into Sideloadly → type your own Apple ID → **Start**. Then on the iPhone: **Settings → General → VPN & Device Management → your Apple ID → Trust**, and **Settings → Privacy & Security → Developer Mode → On** (restarts the phone). AltStore works the same way.
  - With a free Apple ID the app must be re-signed every **7 days** (Sideloadly can refresh it automatically over Wi-Fi; your data stays). A paid Apple Developer account ($99/year) makes it last a year.
  - It installs as **"Salli"** with the Salli icon, the same sign-in and the same cloud data as the Android and web apps.
- **Face ID unlock:** Settings → **App Lock** on → **Face ID Unlock** on. Salli then opens with Face ID (the PIN is still the backup; after a few failed tries iPhone offers your phone passcode). The lock screen shows the Face ID symbol and "Unlock with Face ID". On Android it says Fingerprint as before.
- **Sign in with Face ID:** on the sign-in page, **"Use Face ID to sign in next time"** is on by default — after your password is accepted, Face ID confirms once and the email + password are kept in the iPhone **Keychain** (Android: encrypted storage), on this phone only. After a sign-out the page shows **Sign in with Face ID** and asks for Face ID straight away. Turn it on or off any time in **Settings → Sign in with Face ID**. If the password is changed elsewhere, Salli forgets the saved one and asks for the password once.
- **No PIN right after signing in:** signing in with your password or Face ID now opens the app directly instead of asking for the PIN as well.
- **iPhone notifications:** due reminders now also work in the iPhone app (it asks once for permission).
- **Automatic backups in the Files app (iPhone):** Files → On My iPhone → Salli → Backups.
- **Build file:** Android job now sets Android 7.0 as the minimum (needed by the secure storage used for Face ID / fingerprint sign-in).

## 2.5.0
- **Settle a loan against the same person's lendings (and a lending against their loans):** on a loan, **Pay now** now asks **Cash payment** or **Settle against <person>'s lendings**; on a lending, **Receive Payment** has a third choice **Settle against <person>'s loans**. The person is matched by name (the loan's lender — or the loan name — and the lending name, ignoring capitals and spaces).
  - A breakdown sheet lists that person's open lendings / loans with the name and the remaining amount in its own currency. Pick one to open the settlement page, which shows both sides (you owe / they owe you), the amount to settle (with **Max**), and the balances after.
  - **Different currencies:** an exchange-rate row (⇄ flips the direction; blank = the agreed / app rate) and an optional **reference rate for gain / loss**, the same as transfers. The difference is booked as "Exchange Gain" income / "Exchange Loss" expense in the main currency, without changing any account balance.
  - No cash moves: both the loan and the lending go down, and no account balance changes. The settlement appears in both payment histories; deleting it from either side removes both sides and its exchange gain / loss.

## 2.4.1
- **Transfers between currencies — reference rate:** the exchange-rate card now has **"Reference rate for gain / loss (optional)"**. Type the rate you want the result measured against (e.g. the rate you bought the money at). The exchange gain / loss = amount received at your bank rate − amount at the reference rate, and is booked as before ("Exchange Gain" income / "Exchange Loss" expense in the receiving account). Leave it blank to use the app rate, exactly as before. The ⇄ button flips both rates; editing a transfer keeps its reference rate; the transfer list shows "Ref …".

## 2.4.0
- **iPhone / web version:** the same app now also builds as a web app and is published on GitHub Pages at `https://<your-github-user>.github.io/Salli-Flutter/`. On iPhone open it in **Safari → Share → Add to Home Screen** and it opens full screen like an app, with its own icon. Same sign-in and same cloud data as the Android app.
  - One-time setup (after the first web build has run): GitHub repo → **Settings → Pages → Build and deployment → Source: Deploy from a branch → Branch: gh-pages / (root) → Save**. (GitHub Pages needs a public repo on the free plan.)
  - Not available in the browser (phone-app only): fingerprint unlock (the PIN still works), phone notification-panel reminders (the in-app bell list still works) and the automatic backup copies. "Save to phone" downloads the file; "Share to an app" opens the iPhone share sheet.
- **Works offline (Android and iPhone):** the app now opens straight away with the data saved on the device — no waiting for the internet — and checks the cloud in the background. Changes made offline are kept and synced when you're back online. If the sign-in has expired while offline, your saved data still opens. The web app keeps its files on the iPhone so it opens without internet after the first visit.
- **Build file:** `.github/workflows/build-apk.yml` now has a second, separate job ("web") for the iPhone version. The Android APK job is unchanged and runs on its own, so the web job can never stop the APK.

## 2.3.2
- **Lending amounts are exact on the dashboard:** a lending settlement (cash or against expenses) now shows exactly the amount you typed — e.g. Rs 20,000.00, not Rs 19,999.98. It's worked out from the amount entered, not from the account amount (which is rounded to cents in the account's currency). Existing entries are corrected too.

## 2.3.1
- **Lendings in the dashboard use the lending's own rate:** the money lent, cash received back and "settled against expense" entries (both the settle line and the expense) are now shown in the main currency at the agreed rate entered for that lending — on Home (Cash In / Cash Out / Net Cash Flow), in transaction lists and day totals. Lendings without an agreed rate still use the app rate.
- **+ button:** sits a little higher and is no longer cut off at the top; the bottom bar keeps its size.

## 2.3.0
- **Apple design (new default):** follows Apple's design guidance — iOS system colours (system blue tint, green / red / orange), grouped white cards on light grey (true black + #1C1C1E in dark mode), hairline separators, 17pt semibold centred titles with blue back / action buttons, tighter tracking on large text, 12–16pt rounded controls, iOS-style switches, segmented controls, sheets and dialogs, no Material ripples (soft highlight on touch-down instead).
- **iOS page motion:** pages push in from the right with the page underneath sliding back, and you can **swipe from the left edge to go back** — the page follows your finger 1:1 and can be stopped or reversed mid-way.
- **App style switch:** Settings → Appearance → **App Style**: Apple / Glass / Classic. Apple follows Light / Dark / System. Only the look changed — every feature works the same.

## 2.2.0
- **New look — Glass style:** warm frosted design like the reference video: soft warm backdrop behind every page, milky translucent cards with bright edges and soft shadows, coral accent, a coral "Net Cash Flow" hero card on Home, and numbers that count up smoothly (Net Cash Flow, Cash In, Cash Out, All Accounts Balance). It's on by default; **Settings → Appearance → Glass style** turns it off to go back to Light / Dark / System with your accent colour. Only the look changed — every feature works the same.

## 2.1.1
- **Cash In:** money received when you take a loan (into an account) now counts in Home → Cash In, the Net Cash Flow breakdown, the Cash In transactions list and the trend chart's Cash In line. Income totals are unchanged (a loan is not income).

## 2.1.0
- **Home → Net Cash Flow card:** tap it for the breakdown (Cash In, Cash Out, Net Cash Flow).
- **Home → Cash In / Cash Out:** tap either to open "Cash In Transactions" / "Cash Out Transactions" grouped by day, with a **Filters** button (badge shows how many are on): Date Range (All time, or month + year), Mode (All, Income, Expense, Cash In, Cash Out), name, amount and categories (multi-select with search). The page title follows the mode.
- **Home → My Accounts card:** tap it for "All Accounts Balance" — every included account in the main currency and the total. "See all" still opens My Accounts.
- **My Accounts page:** each wallet now has **Balance Re-correction**, an **Include** switch (include / leave out of the total balance), a ☰ handle to **drag and reorder**, and **long press** to set it as the default wallet.

## 2.0.9
- **Agreed exchange rates (loans & lendings):** when the loan / lending isn't in USD, other currencies are entered against USD (e.g. on an LKR loan: "1 USD = x LKR" and "1 USD = x MVR"). The MVR ⇄ LKR rate is worked out automatically from those two (if the USD row is empty, the app's USD rate is used).
- **Lendings — settle against expenses:** now has the same currency button as Cash settle. Changing it converts the amount using the lending's agreed rate first (else the app rate) and shows how much comes off the balance.

## 2.0.8
- **Phone navigation bar:** with the 3-button bar, every page and bottom sheet now stops above the buttons (Quick Save, Save etc. are no longer hidden). With swipe gestures the app stays full screen.
- **Lendings — agreed exchange rates:** New / Edit Lending has "Agreed exchange rates (optional)", same as loans. The amount taken from the account, the balance in other currencies (net worth, overview) and received payments use the agreed rate first; without one the app rate is used. Shown on the lending page as "Agreed rate".
- **Lendings — settle against expenses:** "Receive Payment" now asks how to settle: **Cash settle** (as before) or **Settle against expenses** (e.g. they paid for your food). The lending goes down and the amount is booked as an expense in the chosen category; your account balances don't change. Deleting that payment removes the expense too.

## 2.0.7
- **Side menu:** going back from any section no longer shows the menu moving / half-closing. The menu now closes fully while the section opens.

## 2.0.6
- **Smoother page opening from the side menu:** the page now slides in first and the menu closes behind it (before, both animated at once). Cards no longer fade in one by one while a page opens, which was what made My Accounts, Financial Overview, Categories, Tags, Account Setup, Customize Dashboard and Settings lag. Every page now opens at the same speed as Transfers.

## 2.0.5
- **Faster, smoother page changes:** opening and closing pages now takes 0.3 s (was about 0.45 s) with a lighter slide-and-fade; cards settle in quicker too.

## 2.0.4
- **Add Expense / Income:** fixed the "Select Category" title showing one letter per line; the amount now types cleanly (no doubled / blurry numbers) and only the newest digit glides in.

## 2.0.3
- **Add Expense / Add Income** works like the web app now: **Select Category** (search, Frequently Used, all categories in a grid, subcategory picker, Create) → **Select Account + calculator** (7 8 9 ÷ … C 0 ⌫ + . =) with **Quick Save** or **Add More Details** → **Add Note, Tags, Receipt, or Date** (date & time, spending plan, tags, conversion rate for foreign-currency accounts, note, receipt photo) → **Save**. Editing a saved transaction, SMS drafts and spending-plan "Add transaction" still use the existing form.
- **Lendings:** new **Lending taken date** on New / Edit Lending; the lending and its "lend" transaction use that date.
- **Budget:** removed the empty gap at the top of the page.
- **Smoother animations:** cards ease in and sink slightly when tapped, page changes slide, fade and scale, and the new add flow animates between steps.
- **Phone notifications:** due reminders (loans, lendings, subscriptions, installments, recurring, cards, budgets, to-dos, SMS drafts) now also appear in the phone's notification panel. They're sent when the app opens or comes back, and upcoming dues are scheduled for 9:00 AM on the due day even if the app is closed. Android asks once for permission — tap **Allow**.
- **Build file:** `.github/workflows/build-apk.yml` has a new "Phone notifications support" step — replace it too.

## 2.0.2
- **Transfer money:** From / To account are tappable boxes again (icon, name, currency · balance, ›) with the swap button between them. Tapping opens a "From Account" / "To Account" list of all accounts with balances and a ✓ on the selected one.
- **Home → Spending Trend:** tapping or dragging now glides the cursor line, dots and tooltip smoothly to the new day.
- **Loans → loan page ⋮:** new **Close loan** (Close without paying / Pay and complete from an account) and **Manual override** (Mark as Settled / Reopen with Custom Balance). A closed or settled loan shows PAID, moves to Paid Loans and is removed from liabilities. Saved on the loan as `settled` / `remainAdj` (the web app ignores these fields for now).
- **Account page** (tap an account → Transactions): green header with the balance and the month's In / Out, month chips going back through your history, day groups with in / out totals, an empty state, a + button (Add Expense with this account already chosen) and a ⋮ menu: Edit Account, Create Account, Correct Balance, Set as Default Wallet, Delete Account.

## 2.0.1 — Correction 3
- **Transfers:** typing in "Amount received" or clearing the exchange rate no longer jumps the cursor to the amount box.
- **Account selection everywhere** (lending, add / edit transaction, transfers, card payments, loans, goals, plans…) is now a sideways-scrolling row of account cards with the balance, like the web app.
- **Privacy & lock:** with App Lock on, the app switcher (recents) shows the Salli cover instead of your details. When the lock time has passed, reopening shows the Salli lock screen with fingerprint / face unlock (or PIN) **above the page you were on** — after unlocking you're back exactly where you stopped.
- **Keyboard fix:** after the keyboard closes the page is redrawn, so no part of the screen stays blank.
- **Back button on Home** asks "Exit App? Do you really want to exit the app?" (other tabs go back to Home first).
- **Home:** account tiles scroll sideways under My Accounts (tap to open the account), "Credit cards available" line; **Spending Trend** is now a line chart (Income, Expense, Cash In, Cash Out) with touch / drag tooltips and Monthly / Weekly; **Monthly Budgeting** cards.
- **Financial Overview:** Share button opens the phone's share menu.
- **Loan Analyzer** rebuilt: 3 steps (Loan Basics with loan type & typical rates, term in months or years, interest rate **or** monthly installment; Your Finances; Review & Analyze with processing fees) → **Loan Analysis** (status, EMI, end date, principal vs interest, Why? risk factors, total payment / interest, income breakdown, insights; Analysis tab with yearly → monthly amortization schedule and extra-payment savings) and **Compare Loans** (Loan A vs Loan B side by side).

## Round 7 (all sections native)
- **Reports → Share**: download or share the report as a **PDF** or an **Excel (.xlsx)** file (Save to phone or Share to Gmail / Drive / WhatsApp). Bank statements are included when switched on in Export settings.
- **Backup & Restore**: Backup Now (save to phone or share), Restore Data from a backup file (same file format as the web app — backups move between both apps), Export all transactions to Excel, **Automatic backup** (daily / weekly / monthly copy kept on the phone) and **Also send to Gmail** (when due, Salli opens the share menu with the backup attached).
- **App Lock**: 4-digit PIN (the same PIN works in the web app) and **Biometric Unlock** (fingerprint / face). Locks again after a minute in the background. "Forgot PIN?" turns the lock off after you enter your account password.
- **Settings**: profile (saved to your account), Light / Dark / System, **accent colour**, **font size**, **Currency Settings** (functional currency, my currencies), **Exchange Rates** (manual rates, reference rates, update from the internet), **Notification Settings**, cloud sync, sign out, Erase Data.
- **Notifications** bell on Home: bills & due dates, budget alerts, subscriptions, installments, loans, cards, lendings, to-dos, recurring and SMS drafts.
- **SMS Automation / SMS Parser / SMS Drafts**: paste bank messages; OTPs and promotions are skipped, account numbers masked; review each draft or Save all.
- **Admin approvals** (admins only): approve, reject or suspend registrations.
- Not included: the language switch (the native app is English for now).

**Build file update (needed once for fingerprint unlock):** replace the content of `.github/workflows/build-apk.yml` on GitHub with the new `build-apk.yml` (adds the fingerprint permission). Without it the app still builds and the PIN lock works; only fingerprint unlock is unavailable.

## Round 6
- **Analytics tab**: General (10 spending highlights, daily income / expense bars, spending by account, category donut with drill-down), Expense Category and Income Category grids, last-12-month chips and a custom date range.
- **Reports tab**: History of generated reports and the generator (This Month, Last Month, Last 3 / 6 / 12 Months, custom range). Report preview with the web report's sections: summary, Financial Health Score with breakdown and recommendations, Net Worth Statement, Cash Flow, Spending Analysis (category bar, day-of-week, transaction sizes), Budget Performance, Debt & Liabilities, Expense Prediction, Behavioral Insights, Top Transactions, Transaction List and Bank Statements — toggled in Export settings (shared with the web app). Copy summary to share. *(PDF / Excel files come in round 7.)*
- **Customize Dashboard**: drag to reorder and switch Home widgets on / off (Due Soon, Balance Overview, My Accounts, Fixed Deposits, Recent Transactions, Spending Trend, Budget Progress, Upcoming Subscriptions, Installment Overview, Loan Overview, Expense Summary, Standing Orders) — same layout setting as the web app.
- **Goals**: active / completed, new / edit (target, date, already saved, icon), goal page with ring, remaining, needed per month, **Add Money / Withdraw** (optionally from / to an account), mark completed, delete.
- **To-Do List** and **Priority Board** (importance × urgency: Do first / Schedule / Delegate / Later, category, reasons, estimated cost in any currency).
- **Tags**: add / rename (renames on every transaction) / delete; tag chips in Add / Edit transaction.
- **Account Setup**: asset & liability groups (name, Assets / Liabilities, balance-sheet type), used by My Assets and the Financial Overview.

## Round 5
- **Loans**: Unpaid / Paid tabs, All / Bank / Personal filter, OVERDUE badges. Add / edit (bank or personal, lender, currency — locked after payments, amount, interest, tenure, first instalment, **agreed exchange rates** per currency with ⇄ swap, optional "money received into" account). Loan page with remaining balance (and main-currency value at the agreed rate), % repaid, EMI, loan information, upcoming schedule with interest / principal, **Pay now** (red **PAY NOW - OVERDUE** when late) in any currency with bank fee, payment history with **Edit / Delete payment**, edit / delete loan (removes its transactions like the web app).
- **Loan Analyzer**: EMI, total interest / payable, principal vs interest bar, EMI-to-income check, extra monthly payment savings, yearly breakdown.
- **Lendings**: Outstanding / Received, new / edit lending (currency, paid-from account with conversion), lending page with totals, progress, information, **Receive Payment** in any currency, payment history (edit / delete), timeline, delete.
- **My Assets & Fixed Deposits**: assets by type, add / edit / delete; FDs with currency, rate (yearly / monthly), term, monthly or at-maturity interest into an account — interest is posted automatically on each date (shared "posted" list with the web app, so nothing is added twice).
- **Financial Overview**: net worth, health badge, assets / liabilities with change vs last month, balance sheet groups, assets-vs-liabilities ring, insights, copy summary.
- **Due Soon** card on the Home screen (overdue or due within 7 days: loans, lendings, subscriptions, recurring, installments) — tap to open, ✕ to dismiss (shared with the web app).
- Loan and lending transactions in any list now open their loan / lending.

## Round 4
- **Side menu** (☰ on the Home screen, or swipe from the left edge): profile header, SMS Automation card and the same sections as the web app — Finance, Planning, Loans & Assets, Productivity, Settings (and Administration for admins). Sections that are not rebuilt yet are marked "soon".
- **Subscriptions, Recurring Expenses and Installments moved to the side menu**; the Budget tab now shows budgets only.
- **Monthly Plan**: intro (with "Don't show this again"), plan list with on-track / over-plan progress, create / edit (name, month, income in any currency, Monthly Expenses by category, Loan Payments, Credit Card Payments, Saving Goals — each amount in any currency), remaining amount with hide/show, "Create Monthly Budgets?" for new plans, plan details with donut chart and per-category spending, Monthly Overview (planned vs actual), delete.
- **Spending Plan**: list with progress and Safe / Warning / Over, create / edit (name, description, start / end date, budget limit, planned expenses), details with remaining balance, limit / planned / unplanned / spent, mood card, by-category progress, transactions + planned items with sort / show / category filters, **Add Transaction** (linked to the plan) and **Add Planned Expense**, delete (transactions are unlinked, not deleted).
- Add / edit expense now has a **Spending plan** selector, like the web app.
- **OT & Salary**: Overview (days logged, worked days, OT hours, today, missing days, day breakdown, hours), Daily Log, Pay Preview (earnings, OT pay, no-pay, EPF, deductions, net), Setup (basic, OT rate, working days, standard hours, Auto-OT, EPF / ETF, allowances with EPF-eligible, deductions), add / edit / delete day entries.
- Credit Cards list page (from the side menu).

## Round 3
- **Budget tab** (replaces "coming soon"): total budgeted / spent / left with a ring, budget cards with progress (green → orange at 80 % → red), days left. Create / edit (amount, name, daily · weekly · monthly · quarterly · yearly, categories incl. subcategories), budget details with safe daily spend, spending by category and the period's transactions, delete.
- **Subscriptions**: This Month card (paid vs due, monthly total), upcoming payments (60 days), search, All / Active / Overdue. Add / edit (name, amount, currency, category, start, frequency, next date, billed-to account, notes, auto-renew, reminder days). Details with **Pay now**, payment history with **Edit / Delete payment** (deleting the latest payment moves the next date back), Pause / Resume, Delete.
- **Recurring expenses**: list with missed periods, add / edit (amount, name, category, daily · weekly · monthly with day of month · yearly, start, account), details with **Make Payment** and payment history, delete (recorded payments stay in transactions).
- **Installments**: Overview (outstanding, progress ring, upcoming / overdue / active plans, next payment, 30-day commitment), Active / Completed with search, 4-step **New Installment** wizard (advance + account, count, each amount, first due date, already-paid count, pay-from, reminder), plan details with Schedule / Payments, **Make Payment**, delete payment, delete plan.
- Tapping a subscription, recurring or installment payment in any transaction list now opens its plan.
- All of this reads and writes the same data as the web app (same fields and rules), so changes show up in both.
- Not in this round: spending plans / monthly plan (moved to round 4).

## Round 2
- **Transfers** between accounts (incl. credit cards): optional own exchange rate ("1 MVR = 17 LKR", tap to swap) or the amount received; the difference to the app rate is booked as **Exchange Gain / Loss** in the receiving account, exactly like the web app. Fee, date, note. Transfer list with ⋮ Edit / Delete; transfers can also be edited from their transaction.
- **Credit cards**: add / edit (limit, available, billing & due day with grace period, interest, minimum %), card page with available, % used, due date and minimum, monthly transactions, **Pay Now** (Full / Minimum / custom from a wallet).
- **Accounts**: delete (with its transactions, like the web app); currency is locked once an account has transactions.
- **Categories**: income / expense, search, add / edit (name, main category, icon), subcategories, delete (transactions keep their entry; subcategories become main). A **New** category button is also in Add Expense / Income.

## Round 1
- Sign in / create account / forgot password, approval waiting screen, first-time profile details — same accounts and approval process as the web app.
- Works offline: data is saved on the phone first and uploaded when online. If the web app changed the data meanwhile you choose which copy to keep — nothing is overwritten silently.
- Dashboard: Net Cash Flow (Cash In / Cash Out, Income / Expense), My Accounts balance, recent transactions by day.
- Accounts: wallets and credit cards with balances; add/edit wallets (name, currency, balance); transactions per account.
- Transactions: search, month and type filters, details; add / edit / delete income and expenses.
- Light / Dark (true black) / System appearance, your accent colour from the web app, smooth page transitions and haptic feedback.
- Loan, lending and other linked entries are shown but are edited in the web app for now, so their links stay correct. Their main-currency values use each loan's agreed rate, like the web app.

## Next
Every section of the web app now has a native screen. Report anything missing or different and it will be corrected.

## Safety of your data
The app keeps your cloud data exactly as the web app saved it and only changes the parts it knows about. Every upload sends the whole document back, so nothing the web app stores is lost.
