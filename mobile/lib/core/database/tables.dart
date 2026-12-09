import 'package:drift/drift.dart';


class Users extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get fullName => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get name => text()();
  TextColumn get kind => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get name => text()();
  TextColumn get institution => text()();
  TextColumn get type => text()();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  IntColumn get balanceMinor => integer().withDefault(const Constant(0))();
  TextColumn get lastFour => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class Cards extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get name => text()();
  TextColumn get kind => text()();
  TextColumn get lastFour => text().nullable()();
  IntColumn get limitMinor => integer().withDefault(const Constant(0))();
  IntColumn get outstandingMinor => integer().withDefault(const Constant(0))();
  DateTimeColumn get paymentDueAt => dateTime().nullable()();
  TextColumn get colorHex => text().withDefault(const Constant('#1262F5'))();
  TextColumn get cardNetwork => text().withDefault(const Constant('VISA'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get accountId => text().references(Accounts, #id)();
  TextColumn get destinationAccountId => text().nullable().references(Accounts, #id)();
  TextColumn get type => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get category => text()();
  TextColumn get subcategory => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get notes => text().nullable()();
  TextColumn get merchant => text().nullable()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get reviewStatus => text().withDefault(const Constant('confirmed'))();
  TextColumn get paymentRef => text().nullable()();
  BoolColumn get isDuplicateCandidate => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class Plans extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get name => text().withDefault(const Constant('Freedom Plan'))();
  IntColumn get currentAge => integer().withDefault(const Constant(30))();
  IntColumn get retirementAge => integer().withDefault(const Constant(50))();
  IntColumn get currentInvestmentMinor => integer().withDefault(const Constant(0))();
  IntColumn get monthlyInvestmentMinor => integer().withDefault(const Constant(0))();
  IntColumn get monthlyExpenseMinor => integer().withDefault(const Constant(0))();
  RealColumn get annualReturnRate => real().withDefault(const Constant(12.0))();
  RealColumn get inflationRate => real().withDefault(const Constant(6.0))();
  RealColumn get withdrawalRate => real().withDefault(const Constant(4.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get title => text()();
  IntColumn get targetAmountMinor => integer()();
  IntColumn get currentSavedMinor => integer().withDefault(const Constant(0))();
  DateTimeColumn get targetDate => dateTime()();
  IntColumn get monthlyContributionMinor => integer().withDefault(const Constant(0))();
  TextColumn get iconName => text().withDefault(const Constant('flag'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class SplitGroups extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get name => text()();
  TextColumn get membersJson => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class SplitExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text().references(SplitGroups, #id)();
  TextColumn get title => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get category => text().withDefault(const Constant('other'))();
  TextColumn get paidByName => text()();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get settledAt => dateTime().nullable()();
  TextColumn get sharesJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get title => text()();
  TextColumn get category => text()();
  TextColumn get fileName => text()();
  IntColumn get fileSize => integer()();
  TextColumn get mimeType => text()();
  DateTimeColumn get renewalAt => dateTime().nullable()();
  TextColumn get encryptedFilePath => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class Subscriptions extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get cardId => text().nullable().references(Cards, #id)();
  TextColumn get accountId => text().nullable().references(Accounts, #id)();
  TextColumn get merchant => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get frequency => text().withDefault(const Constant('monthly'))();
  DateTimeColumn get nextRenewalAt => dateTime().nullable()();
  IntColumn get previousChargeMinor => integer().nullable()();
  BoolColumn get isPriceHike => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Emis extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get name => text()();
  IntColumn get principalMinor => integer()();
  IntColumn get outstandingMinor => integer()();
  IntColumn get annualInterestBps => integer()();
  IntColumn get monthlyEmiMinor => integer()();
  DateTimeColumn get nextDueAt => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class PreferencesTable extends Table {
  TextColumn get id => text()();
  TextColumn get activeProfileId => text()();
  TextColumn get autoLockMinutes => text().withDefault(const Constant('3'))();
  BoolColumn get privacyMode => boolean().withDefault(const Constant(false))();
  BoolColumn get notificationsEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get density => text().withDefault(const Constant('comfortable'))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  BoolColumn get localInsights => boolean().withDefault(const Constant(false))();
  BoolColumn get ambientLight => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class ValuationSnapshots extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  DateTimeColumn get date => dateTime()();
  IntColumn get portfolioValueMinor => integer()();
  IntColumn get netFlowMinor => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


class NotificationCandidates extends Table {
  TextColumn get id => text()();
  TextColumn get packageName => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  DateTimeColumn get postTime => dateTime()();
  IntColumn get extractedAmountMinor => integer().nullable()();
  TextColumn get extractedMerchant => text().nullable()();
  TextColumn get extractedDirection => text().nullable()();
  TextColumn get extractedAccountSuffix => text().nullable()();
  TextColumn get refId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class InvestmentHoldings extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get symbol => text()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get assetType => text()();
  TextColumn get exchange => text().withDefault(const Constant('NSE'))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  RealColumn get quantity => real()();
  IntColumn get averagePriceMinor => integer()();
  IntColumn get currentPriceMinor => integer()();
  TextColumn get folioNumber => text().nullable()();
  TextColumn get schemeCode => text().nullable()();
  TextColumn get priceSource => text().withDefault(const Constant('manual'))();
  TextColumn get investmentMode => text().withDefault(const Constant('onetime'))();
  IntColumn get sipAmountMinor => integer().nullable()();
  RealColumn get stepUpPct => real().nullable()();
  IntColumn get sipDay => integer().nullable()();
  DateTimeColumn get sipStartDate => dateTime().nullable()();
  DateTimeColumn get purchaseDate => dateTime().nullable()();
  TextColumn get goldPurity => text().nullable()();
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();
  RealColumn get couponRatePct => real().nullable()();
  TextColumn get payoutMode => text().nullable()();
  DateTimeColumn get maturityAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class InvestmentTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id)();
  TextColumn get holdingId => text().nullable()();
  TextColumn get symbol => text()();
  TextColumn get assetType => text()();
  TextColumn get action => text()();
  RealColumn get quantity => real()();
  IntColumn get priceMinor => integer()();
  TextColumn get currency => text().nullable()();
  IntColumn get feesMinor => integer().withDefault(const Constant(0))();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncTombstones extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text()();
  TextColumn get collectionName => text()();
  TextColumn get recordId => text()();
  DateTimeColumn get deletedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
