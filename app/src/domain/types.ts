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

export interface CarData {
  name: string;
  price: number;
  maintenance: number;
  startYear?: number;
}

export interface PropertyData {
  name: string;
  basePrice: number;
  monthlyRent: number;
  monthlyMaintenance: number;
  appreciationMultiplier: number;
}

export type PropertyType = 'condo' | 'sf' | 'luxury';

export interface Loan {
  id: string;
  kind: 'student' | 'car' | 'mortgage';
  balance: number;
  annualRate: number;
  termMonths: number;
  monthlyPayment: number;
}

export interface CarHolding {
  id: string; // instance id (uuid-ish)
  catalogId: string;
  purchasePrice: number;
  purchasedAt: { year: number; month: number };
  loanId?: string; // points to Loan.id if financed
}

export interface PropertyHolding {
  id: string;
  type: PropertyType;
  purchasePrice: number;
  purchasedAt: { year: number; month: number };
  loanId?: string;
}

export interface Portfolio {
  cash: number;
  bank: number;
  stocks: Record<string, number>;
  bonds: Record<string, number>;
  crypto: Record<string, number>;
}

export interface YearSnapshot {
  year: number;
  netWorth: number;
  cash: number;
  happiness: number;
  grossAnnual: number;
}

export interface PspSystem {
  totalProjects: number;
  completedProjects: number;
  totalTasks: number;
  completedTasks: number;
  totalHoursTracked: number;
  productivityScore: number;
  qualityScore: number;
  defectRate: number;
  consultingIncome: number;
  monthsSinceLastConsult: number;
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
  cars: CarHolding[];
  properties: PropertyHolding[];
  portfolio: Portfolio;
  pspSystem: PspSystem | null;
  eventCooldowns: Record<string, number>;
  recentLog: LogEntry[];
  yearHistory: YearSnapshot[];
  achievements: string[];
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
  | { type: 'GameStarted'; profession: ProfessionId; startingSalary: number; fixedCosts: number; initialLoans: Loan[]; timestamp: number }
  | { type: 'MonthAdvanced'; timestamp: number }
  | { type: 'SalaryPaid'; gross: number; net: number; timestamp: number }
  | { type: 'FixedCostsPaid'; amount: number; timestamp: number }
  | { type: 'LoanPaymentApplied'; loanId: string; interest: number; principal: number; timestamp: number }
  | { type: 'LoanCleared'; loanId: string; timestamp: number }
  | { type: 'LoanExtraPaymentApplied'; loanId: string; principal: number; timestamp: number }
  | { type: 'EventCardDrawn'; cardId: string; description: string; cashImpact: number; happinessImpact: number; cooldown: number; timestamp: number }
  | { type: 'RaiseApplied'; newAnnualSalary: number; timestamp: number }
  | { type: 'StockPurchased'; symbol: string; shares: number; pricePerShare: number; timestamp: number }
  | { type: 'StockSold'; symbol: string; shares: number; pricePerShare: number; timestamp: number }
  | { type: 'CryptoPurchased'; symbol: string; units: number; pricePerUnit: number; fee: number; timestamp: number }
  | { type: 'CryptoSold'; symbol: string; units: number; pricePerUnit: number; fee: number; timestamp: number }
  | { type: 'BankDeposited'; amount: number; timestamp: number }
  | { type: 'BankWithdrawn'; amount: number; timestamp: number }
  | { type: 'CarPurchased'; carId: string; catalogId: string; price: number; loan: Loan | null; timestamp: number }
  | { type: 'CarSold'; carId: string; salePrice: number; timestamp: number }
  | { type: 'CarMaintenancePaid'; carId: string; amount: number; timestamp: number }
  | { type: 'PropertyPurchased'; propertyId: string; propertyType: PropertyType; price: number; loan: Loan | null; timestamp: number }
  | { type: 'PropertySold'; propertyId: string; salePrice: number; timestamp: number }
  | { type: 'PropertyMaintenancePaid'; propertyId: string; amount: number; timestamp: number }
  | { type: 'PropertyRentReceived'; propertyId: string; amount: number; timestamp: number }
  | { type: 'PspProjectCreated'; projectName: string; timestamp: number }
  | { type: 'PspTaskAdded'; title: string; estimateHours: number; timestamp: number }
  | { type: 'PspTimeRecorded'; hours: number; timestamp: number }
  | { type: 'PspDefectsRecorded'; defects: number; loc: number; newDefectRate: number; newQualityScore: number; timestamp: number }
  | { type: 'PspConsultingPaid'; amount: number; timestamp: number }
  | { type: 'YearEnded'; snapshot: YearSnapshot; newAchievements: string[]; timestamp: number }
  | { type: 'GameOver'; reason: string; timestamp: number };

// Commands: player intents. May be rejected before becoming events.
export type GameCommand =
  | { type: 'StartGame'; profession: ProfessionId }
  | { type: 'AdvanceMonth' }
  | { type: 'BuyStock'; symbol: string; shares: number }
  | { type: 'SellStock'; symbol: string; shares: number }
  | { type: 'BuyCrypto'; symbol: string; units: number }
  | { type: 'SellCrypto'; symbol: string; units: number }
  | { type: 'Deposit'; amount: number }
  | { type: 'Withdraw'; amount: number }
  | { type: 'PayLoanExtra'; loanId: string; amount: number }
  | { type: 'BuyCar'; catalogId: string; financed: boolean }
  | { type: 'SellCar'; carId: string }
  | { type: 'BuyProperty'; propertyType: PropertyType; financed: boolean }
  | { type: 'SellProperty'; propertyId: string }
  | { type: 'PspProjectCreate'; name: string }
  | { type: 'PspTaskAdd'; title: string; estimateHours: number }
  | { type: 'PspRecordTime'; hours: number }
  | { type: 'PspRecordDefects'; defects: number; loc: number }
  | { type: 'PspConsult' };
