export type ProfessionId = string;

export interface ProfessionData {
  title: string;
  salaryRange: [number, number];
  raise: number;
  studentLoan: { principal: number; annualRate: number; termMonths: number };
  fixedCosts: { food: number; housing: number };
  usesPsp?: boolean;
}

export interface EventCard {
  id: string;
  category: string;
  weight: number;
  cooldown: number;
  costRange: [number, number];
  effects: { happiness?: number };
  description: string;
  detailedDescription: string;
}

export interface StockData {
  name: string;
  sector: string;
  base: number;
  trend: number;
}

export interface CryptoData {
  name: string;
  base: number;
  trend: number;
  startYear: number;
}

export interface Loan {
  id: string;
  kind: 'student' | 'car' | 'mortgage';
  balance: number;
  annualRate: number;
  termMonths: number;
  monthlyPayment: number;
}

export interface Portfolio {
  cash: number;
  bank: number;
  stocks: Record<string, number>;
  bonds: Record<string, number>;
  crypto: Record<string, number>;
}

export interface GameState {
  ageYears: number;
  currentYear: number;
  currentMonth: number;
  professionId: ProfessionId | null;
  grossAnnual: number;
  fixedCosts: number;
  happiness: number;
  negativeCashStreak: number;
  loans: Loan[];
  portfolio: Portfolio;
  eventCooldowns: Record<string, number>;
  recentLog: LogEntry[];
  gameOver: false | { reason: string };
}

export interface LogEntry {
  timestamp: number;
  text: string;
  kind: 'info' | 'income' | 'expense' | 'warning' | 'event' | 'gameover';
}

// Events: things that have happened. Stored in the event log.
// Adding a new variant here breaks the reducer's exhaustive switch
// at compile time — that's the design, not an inconvenience.
export type GameEvent =
  | {
      type: 'GameStarted';
      profession: ProfessionId;
      startingSalary: number;
      fixedCosts: number;
      initialLoans: Loan[];
      timestamp: number;
    }
  | { type: 'MonthAdvanced'; timestamp: number }
  | { type: 'SalaryPaid'; gross: number; net: number; timestamp: number }
  | { type: 'FixedCostsPaid'; amount: number; timestamp: number }
  | { type: 'LoanPaymentApplied'; loanId: string; interest: number; principal: number; timestamp: number }
  | { type: 'LoanCleared'; loanId: string; timestamp: number }
  | { type: 'EventCardDrawn'; cardId: string; description: string; cashImpact: number; happinessImpact: number; cooldown: number; timestamp: number }
  | { type: 'RaiseApplied'; newAnnualSalary: number; timestamp: number }
  | { type: 'StockPurchased'; symbol: string; shares: number; pricePerShare: number; timestamp: number }
  | { type: 'StockSold'; symbol: string; shares: number; pricePerShare: number; timestamp: number }
  | { type: 'GameOver'; reason: string; timestamp: number };

// Commands: player intents. May be rejected before becoming events.
export type GameCommand =
  | { type: 'StartGame'; profession: ProfessionId }
  | { type: 'AdvanceMonth' }
  | { type: 'BuyStock'; symbol: string; shares: number }
  | { type: 'SellStock'; symbol: string; shares: number };
