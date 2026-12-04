/// Plain-language money words: each spelled out, explained in one sentence,
/// and paired with a dollar example. Used by "Tap to learn" on Learn cards
/// and by the Calculator's Word lookup.
library;

import 'learn_widgets.dart';

const apr = Term(
  'Yearly borrowing cost (APR)',
  'APR means Annual Percentage Rate: what a loan or credit card charges you '
      'each year to borrow money.',
  'At 22% APR, \$1,000 of card debt adds about \$220 in interest in a year.',
  aka: 'annual percentage rate interest rate',
);

const apy = Term(
  'Yearly savings growth (APY)',
  'APY means Annual Percentage Yield: what a bank pays you in a year for '
      'keeping money there, including interest earned on past interest.',
  'At 4% APY, \$1,000 grows to about \$1,040 after a year.',
  aka: 'annual percentage yield savings rate',
);

const hysa = Term(
  'High-rate savings account (HYSA)',
  'HYSA means High-Yield Savings Account: an online savings account that '
      'usually pays much more than a walk-in bank.',
  'About 4% a year online vs. 0.01% at many big banks: \$40 vs. 10¢ a year '
      'on \$1,000.',
  aka: 'high yield savings account online bank',
);

const inflation = Term(
  'Rising prices (inflation)',
  'How much everyday things like food and rent go up each year.',
  'If prices rise 3.9% and your bank pays 0.4%, your money buys less next '
      'year: \$1,000 buys about \$966 worth of today\'s things.',
  aka: 'cpi consumer price index',
);

const depositProtection = Term(
  'Government deposit protection (FDIC / NCUA)',
  'Federal protection that covers your money if a bank fails: FDIC for '
      'banks, NCUA for credit unions.',
  'Covers up to \$250,000 per person, per bank.',
  aka: 'fdic ncua insurance insured',
);

const flatVsSnowball = Term(
  'Flat vs. snowball growth',
  'Flat (simple) interest pays only on what you put in. Snowball '
      '(compound) interest also pays on the interest you already earned.',
  '\$5,000 at 7% for 30 years: about \$15,500 flat vs. about \$38,000 '
      'snowball.',
  aka: 'simple compound compounding interest',
);

const deferredInterest = Term(
  '"0% deferred interest"',
  'A deal that charges no interest only if you pay it all off by the '
      'deadline. Miss it, and interest is added back from day one.',
  'A \$1,200 purchase at 25% could suddenly cost about \$300 extra if '
      'even \$1 is left after the promo ends.',
  aka: 'zero percent promo deferred',
);

const teaserRate = Term(
  'Teaser rate',
  'A high savings rate that only lasts a few months, then drops.',
  '4.70% for 6 months, then 0.80%: on \$5,000 that\'s about \$235 a year '
      'falling to \$40.',
  aka: 'promotional rate intro rate',
);

const originationFee = Term(
  'Origination fee',
  'An upfront fee for making a loan, often taken out of the money you get.',
  'A 5% fee on a \$10,000 loan means you get \$9,500 but still owe '
      '\$10,000.',
  aka: 'loan fee upfront fee',
);

const minimumPayment = Term(
  'Minimum payment',
  'The smallest amount a card lets you pay each month. Paying only this '
      'keeps you in debt much longer.',
  'Paying \$150 a month on \$6,678 at 22% takes about 8 years and '
      'about \$7,700 in interest.',
  aka: 'credit card minimum',
);

const loanTerm = Term(
  'Loan length (term)',
  'How many months you take to pay a loan back. Longer means smaller '
      'monthly bills but more interest in total.',
  'A \$30,000 car loan: 60 months vs. 72 months can lower the bill by only '
      '\$11 a month but cost about \$6,200 more.',
  aka: 'term months',
);

const principal = Term(
  'Principal',
  'The money you borrowed (or put in), not counting interest.',
  'On a \$30,000 car loan, the principal is \$30,000; everything above it '
      'is interest.',
  aka: 'balance amount borrowed',
);

const cd = Term(
  'Certificate of deposit (CD)',
  'A savings account where you agree to leave money alone for a set time '
      'in return for a fixed rate.',
  '\$1,000 in a 1-year CD at 5.1% earns about \$51; taking it out early '
      'usually costs a fee.',
  aka: 'cd certificate deposit',
);

const bnpl = Term(
  'Buy now, pay later (BNPL)',
  'Splitting a purchase into a few payments. Easy to stack several at '
      'once, and late fees can add up.',
  'Four \$25 payments for a \$100 item looks small, but five of these at '
      'once is \$125 due every two weeks.',
  aka: 'pay in 4 installments',
);

const payday = Term(
  'Payday loan',
  'A small, short loan due on your next payday, with a flat fee that is '
      'very expensive as a yearly rate.',
  '\$15 on \$100 for two weeks sounds small, but it equals about 391% a '
      'year.',
  aka: 'cash advance',
);

const creditFreeze = Term(
  'Credit freeze',
  'A free lock on your credit report so no one can open new loans or cards '
      'in your name.',
  'Free at each of the three national credit bureaus; you can lift it any '
      'time you apply for credit.',
  aka: 'freeze lock identity theft',
);

/// Everything in the Word lookup, A–Z by name.
final allTerms =
    [
      apr,
      apy,
      bnpl,
      cd,
      creditFreeze,
      deferredInterest,
      depositProtection,
      flatVsSnowball,
      hysa,
      loanTerm,
      minimumPayment,
      originationFee,
      payday,
      principal,
      inflation,
      teaserRate,
    ]..sort(
      (a, b) =>
          a.name.replaceAll('"', '').compareTo(b.name.replaceAll('"', '')),
    );
