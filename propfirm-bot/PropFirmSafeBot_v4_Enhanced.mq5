//+------------------------------------------------------------------+
//|                  PropFirmSafeBot_v4_Enhanced.mq5                 |
//|        Enhanced version: Advanced risk management, validation    |
//|        and prop firm compliance features                         |
//+------------------------------------------------------------------+
#property copyright "PropFirm Safe Trading"
#property link      "https://www.mql5.com"
#property version   "4.00"
#property strict

// ------------------------- RISK MANAGEMENT INPUTS ------------------
input group "=== Risk Management ==="
input double   InpRiskPercent         = 1.0;    // Risk per trade (% of balance)
input double   InpMaxDailyDrawdownPct = 5.0;    // Max daily drawdown (% blocks trading)
input double   InpMaxTotalDrawdownPct = 10.0;   // Max total drawdown (% emergency stop)
input double   InpMaxDailyProfitPct   = 5.0;    // Max daily profit target (% stops trading)
input int      InpMaxTradesPerDay     = 10;     // Maximum trades per day
input double   InpMinLot              = 0.01;   // Minimum lot size
input double   InpMaxLot              = 10.0;   // Maximum lot size
input double   InpFixedLot            = 0.0;    // Fixed lot (0 = use risk calculation)

// ------------------------- STRATEGY INPUTS -------------------------
input group "=== Strategy Parameters ==="
input int      InpMagicNumber         = 20250317; // Magic number
input int      InpEMAFast             = 9;      // Fast EMA period
input int      InpEMASlow             = 21;     // Slow EMA period
input int      InpATRPeriod           = 14;     // ATR period
input double   InpATRMultiplierSL     = 2.0;    // ATR multiplier for Stop Loss
input double   InpATRMultiplierTP     = 3.0;    // ATR multiplier for Take Profit (0 = disabled)
input int      InpMinStopPoints       = 10;     // Minimum stop loss in points

// ------------------------- POSITION MANAGEMENT INPUTS --------------
input group "=== Position Management ==="
input bool     InpUseTrailingStop     = true;   // Enable trailing stop
input int      InpTrailingStartPoints = 100;    // Trailing start distance (points)
input int      InpTrailingStepPoints  = 50;     // Trailing step (points)
input bool     InpUseBreakEven        = true;   // Enable break-even
input int      InpBreakEvenPoints     = 50;     // Points to move to break-even
input int      InpBreakEvenOffset     = 5;      // Break-even offset (points)

// ------------------------- SAFETY FILTERS --------------------------
input group "=== Safety Filters ==="
input bool     InpEnableTrading       = true;   // Master trading switch
input bool     InpTradeOnNewDayOnly   = true;   // Reset daily limits at day start
input int      InpMaxSpreadPoints     = 20;     // Max allowed spread (points)
input bool     InpCheckSlippage       = true;   // Enable slippage validation
input int      InpMaxSlippagePoints   = 10;     // Max allowed slippage (points)
input bool     InpRequireMinMargin    = true;   // Check minimum free margin
input double   InpMinMarginPercent    = 150.0;  // Min free margin (% of required)

// ------------------------- TIME FILTERS ----------------------------
input group "=== Time Filters ==="
input bool     InpEnableTimeFilter    = false;  // Enable trading hours filter
input int      InpStartHour           = 8;      // Trading start hour (server time)
input int      InpEndHour             = 20;     // Trading end hour (server time)
input bool     InpAvoidNewsTime       = false;  // Avoid trading near news (manual)

// ------------------------- GLOBAL VARIABLES ------------------------
struct DailyStats
  {
   double startBalance;
   double startEquity;
   datetime date;
   int tradesCount;
   double maxProfit;
   double maxDrawdown;
   bool tradingBlocked;
   string blockReason;
  };

DailyStats g_dailyStats;
double g_initialBalance = 0.0;
int g_handleEMAFast = INVALID_HANDLE;
int g_handleEMASlow = INVALID_HANDLE;
int g_handleATR = INVALID_HANDLE;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   // Initialize indicators
   g_handleEMAFast = iMA(_Symbol, _Period, InpEMAFast, 0, MODE_EMA, PRICE_CLOSE);
   g_handleEMASlow = iMA(_Symbol, _Period, InpEMASlow, 0, MODE_EMA, PRICE_CLOSE);
   g_handleATR = iATR(_Symbol, _Period, InpATRPeriod);

   if(g_handleEMAFast == INVALID_HANDLE || g_handleEMASlow == INVALID_HANDLE || g_handleATR == INVALID_HANDLE)
     {
      Print("[ERROR] Failed to create indicators");
      return(INIT_FAILED);
     }

   // Initialize daily statistics
   ResetDailyStats();
   g_initialBalance = AccountInfoDouble(ACCOUNT_BALANCE);

   // Validate inputs
   if(!ValidateInputs())
     {
      Print("[ERROR] Invalid input parameters");
      return(INIT_PARAMETERS_INCORRECT);
     }

   PrintFormat("[INIT] PropFirmSafeBot v4 initialized successfully");
   PrintFormat("[INIT] Balance: %.2f | Risk: %.2f%% | Max DD: %.2f%%",
               g_initialBalance, InpRiskPercent, InpMaxDailyDrawdownPct);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   // Release indicator handles
   if(g_handleEMAFast != INVALID_HANDLE) IndicatorRelease(g_handleEMAFast);
   if(g_handleEMASlow != INVALID_HANDLE) IndicatorRelease(g_handleEMASlow);
   if(g_handleATR != INVALID_HANDLE) IndicatorRelease(g_handleATR);

   PrintFormat("[DEINIT] PropFirmSafeBot v4 stopped. Reason: %d", reason);
   PrintFormat("[STATS] Daily trades: %d | Blocked: %s",
               g_dailyStats.tradesCount, g_dailyStats.tradingBlocked ? "YES" : "NO");
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   // Check master switch
   if(!InpEnableTrading) return;

   // Check daily reset
   CheckDailyReset();

   // Pre-trade validations
   if(!PreTradeValidation()) return;

   // Update indicator data
   if(!UpdateIndicators()) return;

   // Manage existing positions
   ManagePositions();

   // Check for new trade signals
   CheckTradeSignals();
  }

//+------------------------------------------------------------------+
//| Validate input parameters                                        |
//+------------------------------------------------------------------+
bool ValidateInputs()
  {
   if(InpRiskPercent <= 0 || InpRiskPercent > 10)
     {
      PrintFormat("[ERROR] Invalid risk percent: %.2f (must be 0-10)", InpRiskPercent);
      return false;
     }

   if(InpMaxDailyDrawdownPct <= 0 || InpMaxDailyDrawdownPct > 50)
     {
      PrintFormat("[ERROR] Invalid max daily DD: %.2f (must be 0-50)", InpMaxDailyDrawdownPct);
      return false;
     }

   if(InpEMAFast >= InpEMASlow)
     {
      PrintFormat("[ERROR] Fast EMA (%d) must be less than Slow EMA (%d)", InpEMAFast, InpEMASlow);
      return false;
     }

   if(InpATRMultiplierSL <= 0)
     {
      PrintFormat("[ERROR] ATR multiplier SL must be positive: %.2f", InpATRMultiplierSL);
      return false;
     }

   return true;
  }

//+------------------------------------------------------------------+
//| Reset daily statistics                                           |
//+------------------------------------------------------------------+
void ResetDailyStats()
  {
   g_dailyStats.startBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   g_dailyStats.startEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   g_dailyStats.date = TimeCurrent();
   g_dailyStats.tradesCount = 0;
   g_dailyStats.maxProfit = 0.0;
   g_dailyStats.maxDrawdown = 0.0;
   g_dailyStats.tradingBlocked = false;
   g_dailyStats.blockReason = "";

   PrintFormat("[DAILY RESET] New trading day started. Balance: %.2f", g_dailyStats.startBalance);
  }

//+------------------------------------------------------------------+
//| Check if daily reset is needed                                   |
//+------------------------------------------------------------------+
void CheckDailyReset()
  {
   if(!InpTradeOnNewDayOnly) return;

   MqlDateTime currentTime, statsTime;
   TimeToStruct(TimeCurrent(), currentTime);
   TimeToStruct(g_dailyStats.date, statsTime);

   if(currentTime.day != statsTime.day || currentTime.mon != statsTime.mon || currentTime.year != statsTime.year)
     {
      ResetDailyStats();
     }
  }

//+------------------------------------------------------------------+
//| Pre-trade validation checks                                      |
//+------------------------------------------------------------------+
bool PreTradeValidation()
  {
   // Check if already blocked
   if(g_dailyStats.tradingBlocked)
     {
      static datetime lastWarning = 0;
      if(TimeCurrent() - lastWarning > 3600) // Print once per hour
        {
         PrintFormat("[BLOCKED] Trading blocked: %s", g_dailyStats.blockReason);
         lastWarning = TimeCurrent();
        }
      return false;
     }

   // Check connection
   if(!TerminalInfoInteger(TERMINAL_CONNECTED))
     {
      Print("[WARNING] No connection to trade server");
      return false;
     }

   // Check daily drawdown
   if(!CheckDailyDrawdown()) return false;

   // Check total drawdown
   if(!CheckTotalDrawdown()) return false;

   // Check daily profit target
   if(!CheckDailyProfitTarget()) return false;

   // Check max trades per day
   if(!CheckMaxTradesPerDay()) return false;

   // Check spread
   if(!CheckSpread()) return false;

   // Check time filter
   if(!CheckTimeFilter()) return false;

   return true;
  }

//+------------------------------------------------------------------+
//| Check daily drawdown limit                                       |
//+------------------------------------------------------------------+
bool CheckDailyDrawdown()
  {
   double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   double drawdown = g_dailyStats.startBalance - currentBalance;
   double drawdownPct = (g_dailyStats.startBalance > 0) ?
                        (drawdown / g_dailyStats.startBalance * 100.0) : 0.0;

   if(drawdownPct > g_dailyStats.maxDrawdown)
      g_dailyStats.maxDrawdown = drawdownPct;

   if(drawdownPct >= InpMaxDailyDrawdownPct)
     {
      g_dailyStats.tradingBlocked = true;
      g_dailyStats.blockReason = StringFormat("Daily drawdown %.2f%% >= limit %.2f%%",
                                               drawdownPct, InpMaxDailyDrawdownPct);
      PrintFormat("[RISK] %s - TRADING BLOCKED FOR TODAY", g_dailyStats.blockReason);
      return false;
     }

   return true;
  }

//+------------------------------------------------------------------+
//| Check total drawdown limit (from initial balance)                |
//+------------------------------------------------------------------+
bool CheckTotalDrawdown()
  {
   double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   double drawdown = g_initialBalance - currentBalance;
   double drawdownPct = (g_initialBalance > 0) ?
                        (drawdown / g_initialBalance * 100.0) : 0.0;

   if(drawdownPct >= InpMaxTotalDrawdownPct)
     {
      g_dailyStats.tradingBlocked = true;
      g_dailyStats.blockReason = StringFormat("Total drawdown %.2f%% >= limit %.2f%%",
                                               drawdownPct, InpMaxTotalDrawdownPct);
      PrintFormat("[EMERGENCY] %s - TRADING STOPPED", g_dailyStats.blockReason);
      return false;
     }

   return true;
  }

//+------------------------------------------------------------------+
//| Check daily profit target                                        |
//+------------------------------------------------------------------+
bool CheckDailyProfitTarget()
  {
   if(InpMaxDailyProfitPct <= 0) return true;

   double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   double profit = currentBalance - g_dailyStats.startBalance;
   double profitPct = (g_dailyStats.startBalance > 0) ?
                      (profit / g_dailyStats.startBalance * 100.0) : 0.0;

   if(profitPct > g_dailyStats.maxProfit)
      g_dailyStats.maxProfit = profitPct;

   if(profitPct >= InpMaxDailyProfitPct)
     {
      g_dailyStats.tradingBlocked = true;
      g_dailyStats.blockReason = StringFormat("Daily profit target %.2f%% reached (limit %.2f%%)",
                                               profitPct, InpMaxDailyProfitPct);
      PrintFormat("[SUCCESS] %s - TRADING STOPPED FOR TODAY", g_dailyStats.blockReason);
      return false;
     }

   return true;
  }

//+------------------------------------------------------------------+
//| Check maximum trades per day                                     |
//+------------------------------------------------------------------+
bool CheckMaxTradesPerDay()
  {
   if(InpMaxTradesPerDay <= 0) return true;

   if(g_dailyStats.tradesCount >= InpMaxTradesPerDay)
     {
      g_dailyStats.tradingBlocked = true;
      g_dailyStats.blockReason = StringFormat("Max trades per day reached: %d", InpMaxTradesPerDay);
      return false;
     }

   return true;
  }

//+------------------------------------------------------------------+
//| Check spread filter                                              |
//+------------------------------------------------------------------+
bool CheckSpread()
  {
   if(InpMaxSpreadPoints <= 0) return true;

   long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);

   if(spread > InpMaxSpreadPoints)
     {
      static datetime lastWarning = 0;
      if(TimeCurrent() - lastWarning > 300) // Every 5 minutes
        {
         PrintFormat("[FILTER] Spread too high: %d points (max: %d)", spread, InpMaxSpreadPoints);
         lastWarning = TimeCurrent();
        }
      return false;
     }

   return true;
  }

//+------------------------------------------------------------------+
//| Check time filter                                                |
//+------------------------------------------------------------------+
bool CheckTimeFilter()
  {
   if(!InpEnableTimeFilter) return true;

   MqlDateTime time;
   TimeToStruct(TimeCurrent(), time);

   if(time.hour < InpStartHour || time.hour >= InpEndHour)
     {
      return false;
     }

   return true;
  }

//+------------------------------------------------------------------+
//| Update indicator buffers                                         |
//+------------------------------------------------------------------+
bool UpdateIndicators()
  {
   // Copy indicator data - ensure data is ready
   double emaFast[], emaSlow[], atr[];

   if(CopyBuffer(g_handleEMAFast, 0, 0, 3, emaFast) < 3) return false;
   if(CopyBuffer(g_handleEMASlow, 0, 0, 3, emaSlow) < 3) return false;
   if(CopyBuffer(g_handleATR, 0, 0, 3, atr) < 3) return false;

   ArraySetAsSeries(emaFast, true);
   ArraySetAsSeries(emaSlow, true);
   ArraySetAsSeries(atr, true);

   return true;
  }

//+------------------------------------------------------------------+
//| Calculate lot size based on risk                                 |
//+------------------------------------------------------------------+
double CalculateLotSize(double stopPoints)
  {
   // Use fixed lot if specified
   if(InpFixedLot > 0)
     {
      return NormalizeLot(InpFixedLot);
     }

   // Calculate risk-based lot size
   if(stopPoints <= 0) return NormalizeLot(InpMinLot);

   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskMoney = balance * (InpRiskPercent / 100.0);

   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);

   if(tickValue <= 0 || tickSize <= 0 || point <= 0)
     {
      Print("[ERROR] Invalid symbol specifications");
      return NormalizeLot(InpMinLot);
     }

   // Money value per point per lot
   double moneyPerPointPerLot = (tickValue / tickSize) * point;

   if(moneyPerPointPerLot <= 0) return NormalizeLot(InpMinLot);

   double lots = riskMoney / (stopPoints * moneyPerPointPerLot);

   // Check margin requirements if enabled
   if(InpRequireMinMargin)
     {
      double requiredMargin = 0;
      if(!OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, lots, SymbolInfoDouble(_Symbol, SYMBOL_ASK), requiredMargin))
        {
         Print("[ERROR] Failed to calculate margin");
         return NormalizeLot(InpMinLot);
        }

      double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
      double requiredWithBuffer = requiredMargin * (InpMinMarginPercent / 100.0);

      if(freeMargin < requiredWithBuffer)
        {
         PrintFormat("[WARNING] Insufficient margin. Free: %.2f, Required: %.2f",
                     freeMargin, requiredWithBuffer);
         // Reduce lot size
         lots = lots * (freeMargin / requiredWithBuffer) * 0.9; // 90% safety margin
        }
     }

   return NormalizeLot(lots);
  }

//+------------------------------------------------------------------+
//| Normalize lot size to broker requirements                        |
//+------------------------------------------------------------------+
double NormalizeLot(double lots)
  {
   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(minLot <= 0) minLot = InpMinLot;
   if(maxLot <= 0) maxLot = InpMaxLot;
   if(lotStep <= 0) lotStep = 0.01;

   // Limit to input constraints
   if(lots < InpMinLot) lots = InpMinLot;
   if(lots > InpMaxLot) lots = InpMaxLot;

   // Apply broker limits
   if(lots < minLot) lots = minLot;
   if(lots > maxLot) lots = maxLot;

   // Round to lot step
   lots = MathFloor(lots / lotStep) * lotStep;

   // Final check
   if(lots < minLot) lots = minLot;

   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_VOLUME_DIGITS);
   return NormalizeDouble(lots, digits);
  }

//+------------------------------------------------------------------+
//| Get ATR value in points                                          |
//+------------------------------------------------------------------+
double GetATRPoints()
  {
   double atr[];
   if(CopyBuffer(g_handleATR, 0, 0, 1, atr) < 1)
     {
      Print("[ERROR] Failed to get ATR value");
      return 0;
     }

   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(point <= 0) return 0;

   return atr[0] / point;
  }

//+------------------------------------------------------------------+
//| Check for trade signals                                          |
//+------------------------------------------------------------------+
void CheckTradeSignals()
  {
   // Don't open new trades if position exists
   if(HasOpenPosition()) return;

   // Get indicator values
   double emaFast[], emaSlow[];
   if(CopyBuffer(g_handleEMAFast, 0, 0, 3, emaFast) < 3) return;
   if(CopyBuffer(g_handleEMASlow, 0, 0, 3, emaSlow) < 3) return;

   ArraySetAsSeries(emaFast, true);
   ArraySetAsSeries(emaSlow, true);

   // Detect EMA crossover
   bool bullishCross = (emaFast[1] <= emaSlow[1]) && (emaFast[0] > emaSlow[0]);
   bool bearishCross = (emaFast[1] >= emaSlow[1]) && (emaFast[0] < emaSlow[0]);

   // Execute trades
   if(bullishCross)
     {
      OpenTrade(ORDER_TYPE_BUY);
     }
   else if(bearishCross)
     {
      OpenTrade(ORDER_TYPE_SELL);
     }
  }

//+------------------------------------------------------------------+
//| Open a trade with full validation                                |
//+------------------------------------------------------------------+
bool OpenTrade(ENUM_ORDER_TYPE orderType)
  {
   // Get ATR for stop loss calculation
   double atrPoints = GetATRPoints();
   if(atrPoints <= 0)
     {
      Print("[ERROR] Invalid ATR value");
      return false;
     }

   // Calculate stop loss distance
   double stopPoints = MathMax(atrPoints * InpATRMultiplierSL, InpMinStopPoints);

   // Calculate lot size
   double lots = CalculateLotSize(stopPoints);
   if(lots < SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN))
     {
      PrintFormat("[ERROR] Lot size too small: %.2f", lots);
      return false;
     }

   // Get current prices
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);

   // Calculate SL and TP
   double sl = 0, tp = 0, price = 0;

   if(orderType == ORDER_TYPE_BUY)
     {
      price = ask;
      sl = NormalizeDouble(price - (stopPoints * point), (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS));
      if(InpATRMultiplierTP > 0)
        {
         double tpPoints = atrPoints * InpATRMultiplierTP;
         tp = NormalizeDouble(price + (tpPoints * point), (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS));
        }
     }
   else // SELL
     {
      price = bid;
      sl = NormalizeDouble(price + (stopPoints * point), (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS));
      if(InpATRMultiplierTP > 0)
        {
         double tpPoints = atrPoints * InpATRMultiplierTP;
         tp = NormalizeDouble(price - (tpPoints * point), (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS));
        }
     }

   // Prepare trade request
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_DEAL;
   request.symbol = _Symbol;
   request.volume = lots;
   request.type = orderType;
   request.price = price;
   request.sl = sl;
   request.tp = tp;
   request.magic = InpMagicNumber;
   request.deviation = InpCheckSlippage ? InpMaxSlippagePoints : 10;
   request.type_filling = ORDER_FILLING_FOK;
   request.comment = "PropFirmBot_v4";

   // Send order
   if(!OrderSend(request, result))
     {
      PrintFormat("[ERROR] OrderSend failed: code=%d, comment=%s", result.retcode, result.comment);
      return false;
     }

   // Check result
   if(result.retcode != TRADE_RETCODE_DONE && result.retcode != TRADE_RETCODE_PLACED)
     {
      PrintFormat("[ERROR] Order failed: code=%d, comment=%s", result.retcode, result.comment);
      return false;
     }

   // Update statistics
   g_dailyStats.tradesCount++;

   PrintFormat("[TRADE] %s opened | Ticket: %I64u | Lots: %.2f | SL: %.5f | TP: %.5f | Stop: %.1f pts",
               orderType == ORDER_TYPE_BUY ? "BUY" : "SELL",
               result.order, lots, sl, tp, stopPoints);

   return true;
  }

//+------------------------------------------------------------------+
//| Check if EA has open positions                                   |
//+------------------------------------------------------------------+
bool HasOpenPosition()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0)
        {
         if(PositionSelectByTicket(ticket))
           {
            if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
               PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
              {
               return true;
              }
           }
        }
     }
   return false;
  }

//+------------------------------------------------------------------+
//| Manage existing positions                                        |
//+------------------------------------------------------------------+
void ManagePositions()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0)
        {
         if(!PositionSelectByTicket(ticket)) continue;

         if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
         if(PositionGetInteger(POSITION_MAGIC) != InpMagicNumber) continue;

         // Apply trailing stop
         if(InpUseTrailingStop)
            ApplyTrailingStop(ticket);

         // Apply break-even
         if(InpUseBreakEven)
            ApplyBreakEven(ticket);
        }
     }
  }

//+------------------------------------------------------------------+
//| Apply trailing stop to position                                  |
//+------------------------------------------------------------------+
void ApplyTrailingStop(ulong ticket)
  {
   if(!PositionSelectByTicket(ticket)) return;

   ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
   double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
   double currentSL = PositionGetDouble(POSITION_SL);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   double currentPrice = (posType == POSITION_TYPE_BUY) ?
                         SymbolInfoDouble(_Symbol, SYMBOL_BID) :
                         SymbolInfoDouble(_Symbol, SYMBOL_ASK);

   // Calculate profit in points
   double profitPoints = (posType == POSITION_TYPE_BUY) ?
                         (currentPrice - openPrice) / point :
                         (openPrice - currentPrice) / point;

   // Check if profit threshold reached
   if(profitPoints < InpTrailingStartPoints) return;

   // Calculate new stop loss
   double newSL = 0;

   if(posType == POSITION_TYPE_BUY)
     {
      newSL = currentPrice - (InpTrailingStepPoints * point);
      newSL = NormalizeDouble(newSL, digits);

      // Only move SL up
      if(newSL <= currentSL) return;
     }
   else // SELL
     {
      newSL = currentPrice + (InpTrailingStepPoints * point);
      newSL = NormalizeDouble(newSL, digits);

      // Only move SL down
      if(currentSL > 0 && newSL >= currentSL) return;
     }

   // Modify position
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_SLTP;
   request.position = ticket;
   request.sl = newSL;
   request.tp = PositionGetDouble(POSITION_TP);

   if(OrderSend(request, result))
     {
      if(result.retcode == TRADE_RETCODE_DONE)
        {
         PrintFormat("[TRAILING] SL updated for ticket %I64u: %.5f -> %.5f", ticket, currentSL, newSL);
        }
     }
  }

//+------------------------------------------------------------------+
//| Apply break-even to position                                     |
//+------------------------------------------------------------------+
void ApplyBreakEven(ulong ticket)
  {
   if(!PositionSelectByTicket(ticket)) return;

   ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
   double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
   double currentSL = PositionGetDouble(POSITION_SL);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   double currentPrice = (posType == POSITION_TYPE_BUY) ?
                         SymbolInfoDouble(_Symbol, SYMBOL_BID) :
                         SymbolInfoDouble(_Symbol, SYMBOL_ASK);

   // Calculate profit in points
   double profitPoints = (posType == POSITION_TYPE_BUY) ?
                         (currentPrice - openPrice) / point :
                         (openPrice - currentPrice) / point;

   // Check if break-even threshold reached
   if(profitPoints < InpBreakEvenPoints) return;

   // Calculate break-even level with offset
   double beSL = 0;

   if(posType == POSITION_TYPE_BUY)
     {
      beSL = openPrice + (InpBreakEvenOffset * point);
      beSL = NormalizeDouble(beSL, digits);

      // Only move if better than current SL
      if(beSL <= currentSL) return;
     }
   else // SELL
     {
      beSL = openPrice - (InpBreakEvenOffset * point);
      beSL = NormalizeDouble(beSL, digits);

      // Only move if better than current SL
      if(currentSL > 0 && beSL >= currentSL) return;
     }

   // Modify position
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_SLTP;
   request.position = ticket;
   request.sl = beSL;
   request.tp = PositionGetDouble(POSITION_TP);

   if(OrderSend(request, result))
     {
      if(result.retcode == TRADE_RETCODE_DONE)
        {
         PrintFormat("[BREAK-EVEN] SL moved to BE for ticket %I64u: %.5f", ticket, beSL);
        }
     }
  }

//+------------------------------------------------------------------+
//| Get indicator value wrapper with error handling                  |
//+------------------------------------------------------------------+
double iMA(string symbol, ENUM_TIMEFRAMES period, int ma_period, int ma_shift,
           ENUM_MA_METHOD ma_method, ENUM_APPLIED_PRICE applied_price, int shift)
  {
   int handle = iMA(symbol, period, ma_period, ma_shift, ma_method, applied_price);
   if(handle == INVALID_HANDLE) return 0;

   double buffer[];
   ArraySetAsSeries(buffer, true);

   if(CopyBuffer(handle, 0, shift, 1, buffer) < 1)
     {
      IndicatorRelease(handle);
      return 0;
     }

   IndicatorRelease(handle);
   return buffer[0];
  }

//+------------------------------------------------------------------+
//| Get ATR value wrapper with error handling                        |
//+------------------------------------------------------------------+
double iATR(string symbol, ENUM_TIMEFRAMES period, int atr_period, int shift)
  {
   int handle = iATR(symbol, period, atr_period);
   if(handle == INVALID_HANDLE) return 0;

   double buffer[];
   ArraySetAsSeries(buffer, true);

   if(CopyBuffer(handle, 0, shift, 1, buffer) < 1)
     {
      IndicatorRelease(handle);
      return 0;
     }

   IndicatorRelease(handle);
   return buffer[0];
  }

//+------------------------------------------------------------------+
