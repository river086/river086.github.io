import type { GameState, GameCommand, GameEvent, Loan, PropertyType } from './types';
import {
  calculateMonthlyPayment,
  computeNetMonthlySalary,
  loanPaymentBreakdown,
} from './finance';
import { getProfession, cars, realEstate } from './data';
import { randomInt } from './random';
import { drawEventCard } from './events-engine';
import { reduce } from './reducer';
import {
  stockPrice, cryptoPrice, CRYPTO_FEE_RATE,
  carCurrentValue, propertyCurrentValue, monthsBetween,
} from './pricing';
import { checkNewAchievements } from './milestones';

// Net worth computed from any state (for snapshots, milestone tests).
export function computeNetWorth(state: GameState): number {
  let v = state.portfolio.cash + state.portfolio.bank;
  for (const [symbol, shares] of Object.entries(state.portfolio.stocks)) {
    v += shares * stockPrice(symbol, state.currentYear, state.currentMonth);
  }
  for (const [symbol, units] of Object.entries(state.portfolio.crypto)) {
    v += units * cryptoPrice(symbol, state.currentYear, state.currentMonth);
  }
  for (const car of state.cars) {
    const m = monthsBetween(car.purchasedAt.year, car.purchasedAt.month, state.currentYear, state.currentMonth);
    v += carCurrentValue(car.purchasePrice, m);
  }
  for (const property of state.properties) {
    const m = monthsBetween(property.purchasedAt.year, property.purchasedAt.month, state.currentYear, state.currentMonth);
    v += propertyCurrentValue(property.purchasePrice, m);
  }
  for (const loan of state.loans) v -= loan.balance;
  return v;
}

const NON_PROFESSION_FIXED_COSTS = 390 + 20;
const NEGATIVE_CASH_STREAK_LIMIT = 6;
const CAR_LOAN_RATE = 0.06;
const CAR_LOAN_TERM_MONTHS = 60;
const MORTGAGE_RATE = 0.06;
const MORTGAGE_TERM_MONTHS = 360;
const DEFAULT_DOWN_PAYMENT_RATE = 0.20;

function uid(prefix: string): string {
  return `${prefix}_${Math.random().toString(36).slice(2, 10)}`;
}

export function handleCommand(state: GameState, command: GameCommand): GameEvent[] {
  if (state.gameOver) return [];
  const now = Date.now();

  switch (command.type) {
    case 'StartGame': return startGame(state, command, now);
    case 'AdvanceMonth': return buildMonthlyCycle(state, now);
    case 'BuyStock': return buyStock(state, command, now);
    case 'SellStock': return sellStock(state, command, now);
    case 'BuyCrypto': return buyCrypto(state, command, now);
    case 'SellCrypto': return sellCrypto(state, command, now);
    case 'Deposit': return deposit(state, command, now);
    case 'Withdraw': return withdraw(state, command, now);
    case 'PayLoanExtra': return payLoanExtra(state, command, now);
    case 'BuyCar': return buyCar(state, command, now);
    case 'SellCar': return sellCar(state, command, now);
    case 'BuyProperty': return buyProperty(state, command, now);
    case 'SellProperty': return sellProperty(state, command, now);
    case 'PspProjectCreate': return pspProjectCreate(state, command, now);
    case 'PspTaskAdd': return pspTaskAdd(state, command, now);
    case 'PspRecordTime': return pspRecordTime(state, command, now);
    case 'PspRecordDefects': return pspRecordDefects(state, command, now);
    case 'PspConsult': return pspConsult(state, now);
    default: {
      const _exhaustive: never = command;
      return [];
    }
  }
}

const PSP_CONSULT_COOLDOWN_MONTHS = 6;
const PSP_CONSULT_MIN_PRODUCTIVITY = 70;
const PSP_CONSULT_MIN_QUALITY = 65;
const PSP_CONSULT_INCOME_RANGE: [number, number] = [500, 2000];

function pspProjectCreate(state: GameState, cmd: { name: string }, now: number): GameEvent[] {
  if (!state.pspSystem) return [];
  return [{ type: 'PspProjectCreated', projectName: cmd.name || 'Untitled Project', timestamp: now }];
}

function pspTaskAdd(state: GameState, cmd: { title: string; estimateHours: number }, now: number): GameEvent[] {
  if (!state.pspSystem) return [];
  if (cmd.estimateHours <= 0) return [];
  return [{ type: 'PspTaskAdded', title: cmd.title || 'Untitled Task', estimateHours: cmd.estimateHours, timestamp: now }];
}

function pspRecordTime(state: GameState, cmd: { hours: number }, now: number): GameEvent[] {
  if (!state.pspSystem) return [];
  if (cmd.hours <= 0) return [];
  return [{ type: 'PspTimeRecorded', hours: cmd.hours, timestamp: now }];
}

function pspRecordDefects(state: GameState, cmd: { defects: number; loc: number }, now: number): GameEvent[] {
  if (!state.pspSystem) return [];
  if (cmd.defects < 0 || cmd.loc <= 0) return [];
  // Rolling-average defect rate: (existing + new measurement) / 2.
  // Quality drops by defect count, bounded 0-100.
  const newRate = (state.pspSystem.defectRate + (cmd.defects * 1000) / cmd.loc) / 2;
  const newQuality = Math.max(0, Math.min(100, state.pspSystem.qualityScore - cmd.defects));
  return [{
    type: 'PspDefectsRecorded',
    defects: cmd.defects,
    loc: cmd.loc,
    newDefectRate: newRate,
    newQualityScore: newQuality,
    timestamp: now,
  }];
}

function pspConsult(state: GameState, now: number): GameEvent[] {
  if (!state.pspSystem) return [];
  const psp = state.pspSystem;
  if (psp.monthsSinceLastConsult < PSP_CONSULT_COOLDOWN_MONTHS) return [];
  if (psp.productivityScore < PSP_CONSULT_MIN_PRODUCTIVITY) return [];
  if (psp.qualityScore < PSP_CONSULT_MIN_QUALITY) return [];
  const amount = randomInt(PSP_CONSULT_INCOME_RANGE[0], PSP_CONSULT_INCOME_RANGE[1]);
  return [{ type: 'PspConsultingPaid', amount, timestamp: now }];
}

function startGame(state: GameState, command: { profession: string }, now: number): GameEvent[] {
  if (state.professionId !== null) return [];
  const profession = getProfession(command.profession);
  if (!profession) return [];

  const [minSalary, maxSalary] = profession.salaryRange;
  const startingSalary = randomInt(minSalary, maxSalary);

  const initialLoans: Loan[] = [];
  if (profession.studentLoan.principal > 0) {
    const { principal, annualRate, termMonths } = profession.studentLoan;
    initialLoans.push({
      id: 'student_loan',
      kind: 'student',
      balance: principal,
      annualRate,
      termMonths,
      monthlyPayment: calculateMonthlyPayment(principal, annualRate, termMonths),
    });
  }

  const fixedCosts =
    profession.fixedCosts.food + profession.fixedCosts.housing + NON_PROFESSION_FIXED_COSTS;

  return [{
    type: 'GameStarted',
    profession: command.profession,
    startingSalary,
    fixedCosts,
    initialLoans,
    timestamp: now,
  }];
}

function buildMonthlyCycle(state: GameState, now: number): GameEvent[] {
  const events: GameEvent[] = [];
  let projected = state;
  const push = (ev: GameEvent): void => {
    events.push(ev);
    projected = reduce(projected, ev);
  };

  push({
    type: 'SalaryPaid',
    gross: state.grossAnnual / 12,
    net: computeNetMonthlySalary(state.grossAnnual),
    timestamp: now,
  });

  push({ type: 'FixedCostsPaid', amount: state.fixedCosts, timestamp: now });

  for (const car of state.cars) {
    const data = cars[car.catalogId];
    if (data) {
      push({ type: 'CarMaintenancePaid', carId: car.id, amount: data.maintenance, timestamp: now });
    }
  }

  for (const property of state.properties) {
    const data = realEstate[property.type];
    push({ type: 'PropertyMaintenancePaid', propertyId: property.id, amount: data.monthlyMaintenance, timestamp: now });
    push({ type: 'PropertyRentReceived', propertyId: property.id, amount: data.monthlyRent, timestamp: now });
  }

  for (const loan of state.loans) {
    const { interest, principal } = loanPaymentBreakdown(loan);
    push({ type: 'LoanPaymentApplied', loanId: loan.id, interest, principal, timestamp: now });
    if (loan.balance - principal <= 0.005) {
      push({ type: 'LoanCleared', loanId: loan.id, timestamp: now });
    }
  }

  const card = drawEventCard(projected.eventCooldowns);
  if (card) {
    const lo = card.costRange[0];
    const hi = card.costRange[1];
    const cashImpact = lo === hi ? lo : randomInt(lo, hi);
    const happinessImpact = card.effects.happiness ?? 0;
    push({
      type: 'EventCardDrawn',
      cardId: card.id,
      description: card.description,
      cashImpact,
      happinessImpact,
      cooldown: card.cooldown,
      timestamp: now,
    });
  }

  if (state.currentMonth === 12 && state.professionId) {
    const profession = getProfession(state.professionId);
    if (profession) {
      const newAnnualSalary = Math.round(state.grossAnnual * (1 + profession.raise));
      push({ type: 'RaiseApplied', newAnnualSalary, timestamp: now });
    }
  }

  push({ type: 'MonthAdvanced', timestamp: now });

  // If the month tick rolled over from December (state.currentMonth was 12),
  // projected now sits at January of the next year. Emit YearEnded so the
  // UI can show the annual review modal.
  if (state.currentMonth === 12 && !projected.gameOver) {
    const justEndedYear = projected.currentYear - 1;
    const netWorth = computeNetWorth(projected);
    const newAchievements = checkNewAchievements(projected, netWorth, projected.achievements);
    push({
      type: 'YearEnded',
      snapshot: {
        year: justEndedYear,
        netWorth,
        cash: projected.portfolio.cash,
        happiness: projected.happiness,
        grossAnnual: projected.grossAnnual,
      },
      newAchievements,
      timestamp: now,
    });
  }

  if (projected.negativeCashStreak >= NEGATIVE_CASH_STREAK_LIMIT) {
    push({
      type: 'GameOver',
      reason: `Bankruptcy: cash below $0 for ${NEGATIVE_CASH_STREAK_LIMIT} consecutive months`,
      timestamp: now,
    });
  }

  return events;
}

function buyStock(state: GameState, cmd: { symbol: string; shares: number }, now: number): GameEvent[] {
  const price = stockPrice(cmd.symbol, state.currentYear, state.currentMonth);
  if (price <= 0) return [];
  const cost = cmd.shares * price;
  if (state.portfolio.cash < cost) return [];
  return [{
    type: 'StockPurchased',
    symbol: cmd.symbol,
    shares: cmd.shares,
    pricePerShare: price,
    timestamp: now,
  }];
}

function sellStock(state: GameState, cmd: { symbol: string; shares: number }, now: number): GameEvent[] {
  const owned = state.portfolio.stocks[cmd.symbol] ?? 0;
  if (owned < cmd.shares) return [];
  const price = stockPrice(cmd.symbol, state.currentYear, state.currentMonth);
  return [{
    type: 'StockSold',
    symbol: cmd.symbol,
    shares: cmd.shares,
    pricePerShare: price,
    timestamp: now,
  }];
}

function buyCrypto(state: GameState, cmd: { symbol: string; units: number }, now: number): GameEvent[] {
  const price = cryptoPrice(cmd.symbol, state.currentYear, state.currentMonth);
  if (price <= 0) return [];
  const fee = cmd.units * price * CRYPTO_FEE_RATE;
  const cost = cmd.units * price + fee;
  if (state.portfolio.cash < cost) return [];
  return [{
    type: 'CryptoPurchased',
    symbol: cmd.symbol,
    units: cmd.units,
    pricePerUnit: price,
    fee,
    timestamp: now,
  }];
}

function sellCrypto(state: GameState, cmd: { symbol: string; units: number }, now: number): GameEvent[] {
  const owned = state.portfolio.crypto[cmd.symbol] ?? 0;
  if (owned < cmd.units) return [];
  const price = cryptoPrice(cmd.symbol, state.currentYear, state.currentMonth);
  if (price <= 0) return [];
  const fee = cmd.units * price * CRYPTO_FEE_RATE;
  return [{
    type: 'CryptoSold',
    symbol: cmd.symbol,
    units: cmd.units,
    pricePerUnit: price,
    fee,
    timestamp: now,
  }];
}

function deposit(state: GameState, cmd: { amount: number }, now: number): GameEvent[] {
  if (cmd.amount <= 0 || state.portfolio.cash < cmd.amount) return [];
  return [{ type: 'BankDeposited', amount: cmd.amount, timestamp: now }];
}

function withdraw(state: GameState, cmd: { amount: number }, now: number): GameEvent[] {
  if (cmd.amount <= 0 || state.portfolio.bank < cmd.amount) return [];
  return [{ type: 'BankWithdrawn', amount: cmd.amount, timestamp: now }];
}

function payLoanExtra(state: GameState, cmd: { loanId: string; amount: number }, now: number): GameEvent[] {
  const loan = state.loans.find(l => l.id === cmd.loanId);
  if (!loan) return [];
  if (cmd.amount <= 0 || state.portfolio.cash < cmd.amount) return [];
  const principal = Math.min(cmd.amount, loan.balance);
  const events: GameEvent[] = [{
    type: 'LoanExtraPaymentApplied',
    loanId: loan.id,
    principal,
    timestamp: now,
  }];
  if (loan.balance - principal <= 0.005) {
    events.push({ type: 'LoanCleared', loanId: loan.id, timestamp: now });
  }
  return events;
}

function buyCar(state: GameState, cmd: { catalogId: string; financed: boolean }, now: number): GameEvent[] {
  const data = cars[cmd.catalogId];
  if (!data) return [];
  if (data.startYear && state.currentYear < data.startYear) return [];

  if (cmd.financed) {
    const downPayment = data.price * DEFAULT_DOWN_PAYMENT_RATE;
    if (state.portfolio.cash < downPayment) return [];
    const financedAmount = data.price - downPayment;
    const loanId = uid('car_loan');
    const loan: Loan = {
      id: loanId,
      kind: 'car',
      balance: financedAmount,
      annualRate: CAR_LOAN_RATE,
      termMonths: CAR_LOAN_TERM_MONTHS,
      monthlyPayment: calculateMonthlyPayment(financedAmount, CAR_LOAN_RATE, CAR_LOAN_TERM_MONTHS),
    };
    return [{
      type: 'CarPurchased',
      carId: uid('car'),
      catalogId: cmd.catalogId,
      price: data.price,
      loan,
      timestamp: now,
    }];
  }

  if (state.portfolio.cash < data.price) return [];
  return [{
    type: 'CarPurchased',
    carId: uid('car'),
    catalogId: cmd.catalogId,
    price: data.price,
    loan: null,
    timestamp: now,
  }];
}

function sellCar(state: GameState, cmd: { carId: string }, now: number): GameEvent[] {
  const car = state.cars.find(c => c.id === cmd.carId);
  if (!car) return [];
  const monthsOwned = monthsBetween(
    car.purchasedAt.year, car.purchasedAt.month,
    state.currentYear, state.currentMonth,
  );
  const salePrice = Math.round(carCurrentValue(car.purchasePrice, monthsOwned));
  return [{ type: 'CarSold', carId: cmd.carId, salePrice, timestamp: now }];
}

function buyProperty(state: GameState, cmd: { propertyType: PropertyType; financed: boolean }, now: number): GameEvent[] {
  const data = realEstate[cmd.propertyType];
  const price = data.basePrice;

  if (cmd.financed) {
    const downPayment = price * DEFAULT_DOWN_PAYMENT_RATE;
    if (state.portfolio.cash < downPayment) return [];
    const financedAmount = price - downPayment;
    const loanId = uid('mortgage');
    const loan: Loan = {
      id: loanId,
      kind: 'mortgage',
      balance: financedAmount,
      annualRate: MORTGAGE_RATE,
      termMonths: MORTGAGE_TERM_MONTHS,
      monthlyPayment: calculateMonthlyPayment(financedAmount, MORTGAGE_RATE, MORTGAGE_TERM_MONTHS),
    };
    return [{
      type: 'PropertyPurchased',
      propertyId: uid('prop'),
      propertyType: cmd.propertyType,
      price,
      loan,
      timestamp: now,
    }];
  }

  if (state.portfolio.cash < price) return [];
  return [{
    type: 'PropertyPurchased',
    propertyId: uid('prop'),
    propertyType: cmd.propertyType,
    price,
    loan: null,
    timestamp: now,
  }];
}

function sellProperty(state: GameState, cmd: { propertyId: string }, now: number): GameEvent[] {
  const property = state.properties.find(p => p.id === cmd.propertyId);
  if (!property) return [];
  const monthsOwned = monthsBetween(
    property.purchasedAt.year, property.purchasedAt.month,
    state.currentYear, state.currentMonth,
  );
  const salePrice = Math.round(propertyCurrentValue(property.purchasePrice, monthsOwned));
  return [{ type: 'PropertySold', propertyId: cmd.propertyId, salePrice, timestamp: now }];
}
