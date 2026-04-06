class AppRoutes {
  AppRoutes._();

  // Shell / tabs
  static const home = '/home';
  static const dashboard = '/home/dashboard';
  static const transactions = '/home/transactions';
  static const accounts = '/home/accounts';
  static const reports = '/home/reports';

  // Transaction sub-routes
  static const addTransaction = '/home/transactions/add';
  static String transactionDetail(int id) => '/home/transactions/$id';

  // Account sub-routes
  static const addAccount = '/home/accounts/add';
  static String accountDetail(int id) => '/home/accounts/$id';

  // Pushed over shell
  static const budgets = '/budgets';
  static const addBudget = '/budgets/add';
  static const savings = '/savings';
  static const addSavings = '/savings/add';
  static const debts = '/debts';
  static const addDebt = '/debts/add';
  static const recurring = '/recurring';
  static const addRecurring = '/recurring/add';
  static const categories = '/categories';
  static const addCategory = '/categories/add';

  // Settings
  static const settings = '/settings';
  static const settingAppearance = '/settings/appearance';
  static const settingFinance = '/settings/finance';
  static const settingNotifications = '/settings/notifications';
  static const settingSecurity = '/settings/security';
  static const settingBackup = '/settings/backup';
  static const settingAbout = '/settings/about';

  // Auth
  static const login = '/auth/login';
  static const signup = '/auth/signup';
}
