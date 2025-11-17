# PropFirm SafeBot v4 - Quick Start Guide

## 🚀 Get Started in 5 Minutes

### Step 1: Installation (2 minutes)

1. **Copy the EA file** to MetaTrader 5:
   ```
   File → Open Data Folder → MQL5 → Experts
   ```
   Paste: `PropFirmSafeBot_v4_Enhanced.mq5`

2. **Compile** (optional - auto-compiles when first used):
   - Open MetaEditor (F4 from MT5)
   - Open the EA file
   - Press F7 to compile
   - Check for "0 errors"

3. **Restart MT5** or refresh Navigator (Ctrl+N)

### Step 2: First Setup (3 minutes)

1. **Open a chart**:
   - Symbol: EURUSD (or your preferred pair)
   - Timeframe: M15 or M30

2. **Attach the EA**:
   - Drag EA from Navigator onto chart
   - Configuration window will open

3. **Quick Settings** (for first test):
   ```
   === Risk Management ===
   InpRiskPercent = 0.5          (Conservative 0.5%)
   InpMaxDailyDrawdownPct = 4.0  (Stop at 4% daily loss)
   InpMaxTotalDrawdownPct = 8.0  (Emergency stop at 8%)
   InpMaxDailyProfitPct = 3.0    (Lock profits at 3% gain)
   InpMaxTradesPerDay = 5        (Max 5 trades/day)

   === Strategy Parameters ===
   (Keep all defaults for first test)

   === Position Management ===
   InpUseTrailingStop = true
   InpUseBreakEven = true

   === Safety Filters ===
   InpEnableTrading = true
   InpMaxSpreadPoints = 20
   ```

4. **Enable AutoTrading**:
   - Click the "AutoTrading" button in toolbar (should turn green)
   - Check "Allow live trading" in EA properties

---

## ⚡ Pre-Configured Templates

### Template 1: Conservative Demo Test
**Use this for: First demo testing**
```
InpRiskPercent = 0.5
InpMaxDailyDrawdownPct = 3.0
InpMaxTotalDrawdownPct = 6.0
InpMaxDailyProfitPct = 2.0
InpMaxTradesPerDay = 5
InpFixedLot = 0.0
```

### Template 2: FTMO Challenge (5% daily, 10% total)
**Use this for: FTMO, MyForexFunds, similar**
```
InpRiskPercent = 1.0
InpMaxDailyDrawdownPct = 4.5
InpMaxTotalDrawdownPct = 9.0
InpMaxDailyProfitPct = 5.0
InpMaxTradesPerDay = 10
InpFixedLot = 0.0
```

### Template 3: Aggressive Challenge (4% daily, 6% total)
**Use this for: The5ers, FundedNext, strict rules**
```
InpRiskPercent = 0.75
InpMaxDailyDrawdownPct = 3.5
InpMaxTotalDrawdownPct = 5.5
InpMaxDailyProfitPct = 3.0
InpMaxTradesPerDay = 8
InpFixedLot = 0.0
```

---

## 📊 Quick Backtest

### Strategy Tester Setup

1. **Open Strategy Tester** (Ctrl+R)

2. **Basic Settings**:
   ```
   Expert Advisor: PropFirmSafeBot_v4_Enhanced
   Symbol: EURUSD
   Period: M15
   Dates: Last 6 months
   Execution: Every tick based on real ticks
   Initial Deposit: 100,000 (or your challenge amount)
   ```

3. **Expert Properties**:
   - Use Template 1 (Conservative) for first test

4. **Click "Start"**

5. **Check Results**:
   - Max Drawdown < 5%? ✅
   - Profit Factor > 1.3? ✅
   - Total Trades > 20? ✅
   - Win Rate > 40%? ✅

If all ✅, proceed to demo testing!

---

## 🎯 Monitoring Your EA

### What to Watch in MT5

1. **Terminal → Expert Tab**:
   ```
   [INIT]     - EA started successfully
   [TRADE]    - New trade opened
   [TRAILING] - Trailing stop moved
   [BREAK-EVEN] - Stop moved to entry
   [BLOCKED]  - Trading stopped (check reason!)
   [DAILY RESET] - New day, limits reset
   ```

2. **Terminal → Trade Tab**:
   - Open positions
   - Current profit/loss
   - Stop loss and take profit levels

3. **Terminal → Account History**:
   - Closed trades
   - Daily profit/loss
   - Drawdown tracking

### Key Metrics to Monitor

| Metric | Good | Warning | Action Needed |
|--------|------|---------|---------------|
| **Daily Drawdown** | < 2% | 2-4% | > 4% - EA blocks |
| **Total Drawdown** | < 5% | 5-8% | > 8% - EA stops |
| **Win Rate** | > 50% | 40-50% | < 40% - review |
| **Average Win/Loss** | > 1.5:1 | 1:1 - 1.5:1 | < 1:1 - review |
| **Trades/Day** | 2-5 | 5-8 | > 10 - check |

---

## ⚠️ Common First-Time Issues

### Issue 1: EA Not Trading

**Check:**
- [ ] AutoTrading enabled? (toolbar button green)
- [ ] Chart says "Expert Advisors: Enabled"?
- [ ] No "[BLOCKED]" message in Expert tab?
- [ ] Spread < MaxSpreadPoints? (check during market hours)

**Fix:**
```
1. Check InpEnableTrading = true
2. Restart MT5
3. Remove and re-attach EA
4. Check it's market hours (not weekend)
```

### Issue 2: "[BLOCKED] Trading blocked" Message

**Reasons:**
```
1. Daily drawdown limit reached
   → Wait for midnight (server time) reset
   → Or adjust InpMaxDailyDrawdownPct

2. Daily profit target reached
   → Congratulations! Wait for next day
   → Or adjust InpMaxDailyProfitPct

3. Max trades per day reached
   → Wait for daily reset
   → Or increase InpMaxTradesPerDay

4. Total drawdown exceeded
   → EA stopped for safety
   → Review account and strategy
```

### Issue 3: Lot Size Too Small

**Fix:**
```
1. Increase InpRiskPercent (try 1.0%)
2. Check account balance (>$1000?)
3. Or use fixed lot: InpFixedLot = 0.01
```

### Issue 4: Too Many Trades

**Fix:**
```
1. Reduce InpMaxTradesPerDay
2. Increase InpATRMultiplierSL (wider stops = fewer trades)
3. Enable time filter (trade specific hours)
```

---

## 📱 Daily Routine

### Morning (Before Trading Day)

1. ✅ Check MT5 connection
2. ✅ Verify EA is enabled
3. ✅ Review previous day's trades
4. ✅ Check for "[DAILY RESET]" message
5. ✅ Note economic calendar (high impact news)

### During Trading Day

1. 📊 Check open positions every few hours
2. 📈 Monitor drawdown levels
3. 🔔 Watch for block messages
4. 💡 Review signals and entries

### Evening (After Trading Day)

1. 📝 Record daily P&L
2. 📊 Calculate daily drawdown %
3. 🔍 Review closed trades
4. 📈 Update trading journal
5. 🎯 Plan for next day

---

## 🆘 Emergency Procedures

### If Daily Drawdown Approaching Limit

1. **Don't panic** - EA will auto-block at limit
2. **Review open positions** - consider manual close
3. **Check settings** - is risk too high?
4. **Wait for daily reset** - fresh start tomorrow

### If Total Drawdown Warning

1. **EA will stop trading** automatically
2. **Review all trades** - find the issue
3. **Analyze market conditions** - was it normal?
4. **Adjust parameters** - reduce risk
5. **Resume cautiously** - or stop trading

### If Unexpected Behavior

1. **Screenshot the issue**
2. **Check Expert tab logs**
3. **Remove EA from chart**
4. **Restart MT5**
5. **Test on demo first**

---

## 📚 Next Steps

### After Successful Demo Testing (2+ weeks)

1. ✅ Verified profitability?
2. ✅ Max drawdown within limits?
3. ✅ Comfortable with strategy?
4. ✅ Understand all features?

**Then:**
- [ ] Review and optimize settings
- [ ] Test on prop firm demo account
- [ ] Start with minimum lot size
- [ ] Monitor closely first week
- [ ] Scale up gradually

### Learning Resources

1. **Full Documentation**: See `README.md`
2. **Detailed Improvements**: See `IMPROVEMENTS.md`
3. **MQL5 Community**: https://www.mql5.com/
4. **MT5 Documentation**: https://www.metatrader5.com/

---

## 💡 Pro Tips

### Tip 1: Start Small
- Begin with 0.5% risk
- Use demo account first
- Increase gradually as confidence builds

### Tip 2: Track Everything
- Keep a trading journal
- Record all parameter changes
- Note market conditions

### Tip 3: Be Patient
- Don't optimize too quickly
- Let strategy run 2+ weeks before judging
- Focus on drawdown control, not just profit

### Tip 4: Understand Your Prop Firm Rules
- Daily loss limit
- Total loss limit
- Minimum trading days
- Profit target
- Forbidden trading practices

### Tip 5: Have a Plan B
- What if daily limit hit?
- What if losing streak?
- When to stop trading?
- When to adjust parameters?

---

## ✅ Quick Checklist

### Before Going Live/Prop Challenge

- [ ] Backtested on 6+ months data
- [ ] Forward tested on demo 2+ weeks
- [ ] Understand all EA parameters
- [ ] Know your prop firm rules
- [ ] Set appropriate risk limits
- [ ] Tested break-even and trailing
- [ ] Verified spread filter works
- [ ] Comfortable with drawdown control
- [ ] Have monitoring routine
- [ ] Know how to disable EA quickly

**If all checked:** You're ready! Good luck! 🚀

---

## 📞 Support

**Having issues?**
1. Read the full `README.md`
2. Check `IMPROVEMENTS.md` for technical details
3. Review Expert tab logs
4. Search MQL5 community forums
5. Test on demo account first

**Remember:**
- Always test on demo first
- Never risk more than you can afford
- Past performance ≠ future results
- You are responsible for your trading

---

**Happy Trading! Stay Disciplined! 🎯**
