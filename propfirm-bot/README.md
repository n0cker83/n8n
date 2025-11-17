# PropFirm SafeBot v4 - Enhanced Edition

## Overview

PropFirm SafeBot v4 is a professional MetaTrader 5 Expert Advisor designed specifically for prop firm trading accounts. It implements advanced risk management, compliance features, and safety mechanisms to protect your trading capital and meet prop firm requirements.

## Key Features

### 🛡️ Advanced Risk Management

1. **Multi-Layer Drawdown Protection**
   - Daily drawdown limit (blocks trading when exceeded)
   - Total drawdown limit (emergency stop)
   - Real-time monitoring and automatic blocking

2. **Position Sizing**
   - Dynamic lot calculation based on risk percentage
   - ATR-based stop loss sizing
   - Margin requirement validation
   - Min/max lot constraints

3. **Daily Limits**
   - Maximum trades per day
   - Profit target auto-stop
   - Automatic daily reset at midnight

### 📊 Trading Strategy

- **Indicator-Based Signals**: EMA crossover strategy (9/21 default)
- **ATR-Based Stops**: Dynamic stop loss and take profit levels
- **One Position at a Time**: Prevents over-exposure

### 🎯 Position Management

1. **Trailing Stop**
   - Activates after specified profit threshold
   - Customizable step and start distances
   - Only moves in favorable direction

2. **Break-Even**
   - Auto-moves stop to entry price + offset
   - Activates after minimum profit threshold
   - Protects profits once in the green

### 🔒 Safety Filters

1. **Spread Filter**: Blocks trading during high spread conditions
2. **Time Filter**: Optional trading hours restriction
3. **Slippage Control**: Maximum allowed slippage validation
4. **Margin Check**: Ensures sufficient free margin before trading

## Installation

1. **Copy the EA file** to your MetaTrader 5 data folder:
   ```
   MQL5/Experts/PropFirmSafeBot_v4_Enhanced.mq5
   ```

2. **Compile the EA** in MetaEditor (F7) or it will auto-compile when attached to chart

3. **Attach to Chart**:
   - Drag the EA onto your desired chart
   - Configure inputs (see Configuration section)
   - Enable AutoTrading in MT5

## Configuration Guide

### Risk Management Settings

```
InpRiskPercent (1.0%)
  - Percentage of balance to risk per trade
  - Recommended: 0.5-2% for prop firms
  - Lower = more conservative

InpMaxDailyDrawdownPct (5.0%)
  - Maximum daily loss before trading stops
  - Recommended: 3-5% for prop firms
  - Must align with your prop firm rules

InpMaxTotalDrawdownPct (10.0%)
  - Maximum total account drawdown
  - Emergency stop for account protection
  - Recommended: 8-12%

InpMaxDailyProfitPct (5.0%)
  - Daily profit target (stops trading when reached)
  - Set to 0 to disable
  - Prevents over-trading on winning days

InpMaxTradesPerDay (10)
  - Maximum number of trades per day
  - Prevents excessive trading
  - Recommended: 5-15 trades
```

### Strategy Parameters

```
InpMagicNumber (20250317)
  - Unique identifier for this EA
  - Change if running multiple EAs

InpEMAFast (9)
  - Fast EMA period for crossover signals
  - Typical: 9-12

InpEMASlow (21)
  - Slow EMA period for crossover signals
  - Typical: 21-50

InpATRPeriod (14)
  - ATR period for volatility measurement
  - Standard: 14

InpATRMultiplierSL (2.0)
  - Stop loss = ATR × this multiplier
  - Larger = wider stops

InpATRMultiplierTP (3.0)
  - Take profit = ATR × this multiplier
  - Set to 0 to disable TP
  - Recommended: 2-4 (reward:risk ratio)
```

### Position Management

```
InpUseTrailingStop (true)
  - Enable/disable trailing stop feature

InpTrailingStartPoints (100)
  - Profit in points before trailing activates
  - Adjust based on symbol point value

InpTrailingStepPoints (50)
  - Distance of trailing stop from current price
  - Smaller = tighter trailing

InpUseBreakEven (true)
  - Enable/disable break-even feature

InpBreakEvenPoints (50)
  - Profit in points to trigger break-even

InpBreakEvenOffset (5)
  - Points above/below entry for BE stop
  - Prevents stop-out on spread
```

### Safety Filters

```
InpEnableTrading (true)
  - Master on/off switch
  - Disable to stop all trading

InpMaxSpreadPoints (20)
  - Maximum allowed spread in points
  - Prevents trading during high spread
  - Adjust based on symbol (Forex: 10-30, Indices: higher)

InpCheckSlippage (true)
  - Enable slippage validation

InpMaxSlippagePoints (10)
  - Maximum allowed slippage
  - Stricter = more rejected orders

InpRequireMinMargin (true)
  - Check margin before opening trades

InpMinMarginPercent (150.0%)
  - Required free margin as % of margin needed
  - Higher = more conservative
```

### Time Filters (Optional)

```
InpEnableTimeFilter (false)
  - Enable trading hours restriction

InpStartHour (8)
  - Trading start hour (server time)

InpEndHour (20)
  - Trading end hour (server time)
```

## Prop Firm Compliance

### Common Prop Firm Rules

This EA is designed to comply with typical prop firm rules:

1. **Daily Loss Limit**: Configurable via `InpMaxDailyDrawdownPct`
2. **Total Loss Limit**: Configurable via `InpMaxTotalDrawdownPct`
3. **Position Sizing**: Automatic risk-based calculation
4. **No Gambling**: Single position strategy with defined rules
5. **No News Trading**: Can be disabled via time filter

### Recommended Settings by Prop Firm Type

#### FTMO / MyForexFunds Style (5% daily, 10% total)
```
InpRiskPercent = 1.0
InpMaxDailyDrawdownPct = 4.5
InpMaxTotalDrawdownPct = 9.0
InpMaxTradesPerDay = 10
```

#### The5ers / FundedNext Style (4% daily, 6% total)
```
InpRiskPercent = 0.75
InpMaxDailyDrawdownPct = 3.5
InpMaxTotalDrawdownPct = 5.5
InpMaxTradesPerDay = 8
```

#### Conservative Challenge
```
InpRiskPercent = 0.5
InpMaxDailyDrawdownPct = 3.0
InpMaxTotalDrawdownPct = 6.0
InpMaxTradesPerDay = 5
```

## Backtesting Guide

### Strategy Tester Setup

1. **Open Strategy Tester** (Ctrl+R in MT5)

2. **Configure Settings**:
   - Expert Advisor: PropFirmSafeBot_v4_Enhanced
   - Symbol: Your trading symbol (e.g., EURUSD)
   - Period: M15 or M30 recommended
   - Dates: At least 6 months of data
   - Execution: Real ticks or Every tick
   - Initial Deposit: Match your prop firm challenge

3. **Optimization** (Optional):
   - Parameters to optimize:
     - InpRiskPercent (0.5 - 2.0, step 0.25)
     - InpEMAFast (7 - 12, step 1)
     - InpEMASlow (18 - 30, step 2)
     - InpATRMultiplierSL (1.5 - 3.0, step 0.5)
   - Optimization criteria: Balance + Drawdown

4. **Analyze Results**:
   - Max Drawdown < your prop firm limit
   - Win Rate > 45%
   - Profit Factor > 1.3
   - Recovery Factor > 2.0
   - Sharp Ratio > 0.5

## Forward Testing (Demo Account)

**IMPORTANT**: Always test on demo before live/prop trading!

### Demo Testing Checklist

- [ ] Run for at least 2 weeks
- [ ] Test different market conditions (trending, ranging, volatile)
- [ ] Monitor daily drawdown compliance
- [ ] Verify position sizing accuracy
- [ ] Test trailing stop and break-even functionality
- [ ] Check performance during news events
- [ ] Validate spread filter effectiveness

### Monitoring During Demo

Watch the Expert tab in MT5 Terminal for:
- `[TRADE]` - Trade executions
- `[BLOCKED]` - Trading blocks (review reasons)
- `[TRAILING]` - Trailing stop adjustments
- `[BREAK-EVEN]` - Break-even activations
- `[RISK]` - Risk warnings
- `[DAILY RESET]` - Daily limit resets

## Improvements Over v3

### 1. Enhanced Risk Management
- ✅ Total drawdown limit (in addition to daily)
- ✅ Daily profit target auto-stop
- ✅ Maximum trades per day limit
- ✅ Margin requirement validation

### 2. Better Code Quality
- ✅ Proper indicator handle management
- ✅ Input validation on initialization
- ✅ Comprehensive error handling
- ✅ Better function organization and comments

### 3. Additional Safety Features
- ✅ Spread filter to avoid high-cost entries
- ✅ Slippage control
- ✅ Time-based trading restrictions
- ✅ Connection status validation

### 4. Improved Position Management
- ✅ Break-even with offset to prevent spread stop-outs
- ✅ More precise trailing stop logic
- ✅ Better normalization of lot sizes

### 5. Professional Features
- ✅ Detailed logging and statistics
- ✅ Daily stats tracking (trades, profit, drawdown)
- ✅ Block reason reporting
- ✅ Organized input groups

## Troubleshooting

### Common Issues

**Problem**: EA not trading
- ✅ Check `InpEnableTrading` is `true`
- ✅ Verify AutoTrading is enabled in MT5
- ✅ Check Expert tab for block messages
- ✅ Ensure spread is within limits
- ✅ Verify time filter settings

**Problem**: "Trading blocked" message
- ✅ Check daily/total drawdown limits
- ✅ Review maximum trades per day
- ✅ Check if profit target reached
- ✅ Wait for daily reset (midnight server time)

**Problem**: Lot size too small/large
- ✅ Adjust `InpRiskPercent`
- ✅ Check `InpMinLot` and `InpMaxLot`
- ✅ Verify account balance
- ✅ Review `InpATRMultiplierSL` (affects lot calculation)

**Problem**: Trailing stop not working
- ✅ Ensure `InpUseTrailingStop` is `true`
- ✅ Check if profit reached `InpTrailingStartPoints`
- ✅ Adjust points based on symbol (Forex vs Indices)

**Problem**: Indicator errors
- ✅ Ensure indicator periods are valid
- ✅ Check chart has enough historical data
- ✅ Restart EA (remove and re-attach)

## Risk Warnings

⚠️ **IMPORTANT DISCLAIMERS**

1. **No Guarantee of Profit**: This EA is a tool, not a guaranteed profit system
2. **Backtesting ≠ Future Results**: Past performance doesn't guarantee future results
3. **Demo Test Required**: ALWAYS test thoroughly on demo before prop/live
4. **Prop Firm Rules**: Verify EA compliance with YOUR specific prop firm rules
5. **Market Risk**: All trading involves risk of loss
6. **Monitoring Required**: Do not run completely unattended
7. **Version Updates**: Check for bugs and updates regularly

## Support and Updates

### Bug Reports
- Check Expert logs first
- Note exact error messages
- Include input parameters used
- Describe market conditions when issue occurred

### Version History

**v4.0 (Enhanced)** - Current
- Multi-layer risk management
- Advanced safety filters
- Professional prop firm compliance features
- Comprehensive documentation

**v3.0 (Mejorado)** - Previous
- Basic risk management
- EMA crossover strategy
- Trailing stop and break-even

## License

This code is provided for educational and trading purposes.

**Terms**:
- Free to use and modify for personal trading
- No warranty or guarantee provided
- User assumes all trading risks
- Not financial advice

## Best Practices

### Before Going Live

1. ✅ Backtest on historical data (6+ months)
2. ✅ Forward test on demo (2+ weeks)
3. ✅ Verify prop firm rule compliance
4. ✅ Start with minimum risk settings
5. ✅ Monitor first week closely
6. ✅ Keep detailed trading journal

### Ongoing Maintenance

1. 📊 Review performance weekly
2. 🔍 Monitor drawdown trends
3. ⚙️ Adjust parameters based on market conditions
4. 📝 Keep logs of all trades
5. 🚨 Set up alerts for drawdown limits
6. 💾 Backup settings regularly

### Optimization Tips

- Test parameter changes on demo first
- Optimize for drawdown reduction, not just profit
- Consider market regime (trending vs ranging)
- Adjust ATR multipliers for volatility
- Review spread filter during different sessions
- Balance risk vs reward ratio (TP/SL)

## Contact

For questions, suggestions, or prop firm specific configurations, please refer to the MQL5 community or create an issue in the project repository.

---

**Happy Trading! Stay Safe and Disciplined! 🚀**
