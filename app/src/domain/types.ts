export type ProfessionId =
  | 'fast_food_worker'
  | 'software_developer'
  | 'software_developer_psp';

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
  happiness: number;
  negativeCashStreak: number;
  loans: Loan[];
  portfolio: Portfolio;
  gameOver: false | { reason: string };
}

// Events: things that have happened. Stored in the event log.
// Adding a new variant here breaks the reducer's exhaustive switch
// at compile time — that's the design, not an inconvenience.
export type GameEvent =
  | { type: 'GameStarted'; profession: ProfessionId; startingSalary: number; timestamp: number }
  | { type: 'MonthAdvanced'; timestamp: number }
  | { type: 'SalaryPaid'; gross: number; net: number; timestamp: number }
  | { type: 'LoanPaymentApplied'; loanId: string; interest: number; principal: number; timestamp: number }
  | { type: 'LoanCleared'; loanId: string; timestamp: number }
  | { type: 'StockPurchased'; symbol: string; shares: number; pricePerShare: number; timestamp: number }
  | { type: 'StockSold'; symbol: string; shares: number; pricePerShare: number; timestamp: number }
  | { type: 'GameOver'; reason: string; timestamp: number };

// Commands: player intents. May be rejected before becoming events.
export type GameCommand =
  | { type: 'StartGame'; profession: ProfessionId }
  | { type: 'AdvanceMonth' }
  | { type: 'BuyStock'; symbol: string; shares: number }
  | { type: 'SellStock'; symbol: string; shares: number };
