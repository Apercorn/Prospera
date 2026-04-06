Account: The basic object that stores currency
- Name
- Type: Checkings (Accounts designed for daily spending), Savings (Accounts intended for accumulating funds)
- Short text ()
- Currency
- Balance
- Icon and color

The account creation form:
Make sure to update the database table and dao for each
Make sure to add the description for each form field to guide the user

When the user selects a currency, it should open a custom currency drawer (which should be a shared widget) that uses the data from lib/data/currency.json and country.json

when entering a currency value another shared currency value widget for entering numerical values should be used. it should be a numpad but also have math operations on the left, and a checkmark on the right.



Add transaction widget should be a drawer with a numpad where you can input the amount of the transaction along with the other fields really easily.
You should be able to select the currency of transaction. It shouldnt be a form. It should be designed taking into consideration the minimal number of clicks to achieve something


Remove the default categories in the UI and seed them into the database.

Add a new category button:
It should have name, icon and colour
And expense or income


Should be able to just add an uncategorized transaction
Setting to set the default tax and add custom presets that you can just tap


Transaction:
- Category (optional)
- Amount
- Tax (optional)
- Name (optional) (eg: supermarket, starbucks etc) name autofills based on previous transactions
- Note (optional)

https://github.com/fawazahmed0/exchange-api

---

Settings:
- Appearance
- Finance
- Notifications
- Security
- Backup
- About


When a new transaction is being made, the user should be able to mark as reimbursable.
The user will choose:
- Who should reimburse the transaction
- A date by when the transaction should be reimbursed (optional)

Two buttons: Owe me, I owe
"Choose debtor/creditor for this transaction"
If none: button(New Debt)

New Debt:
- Name
- Contact (optional) - should be a choose from contact button that autofills info
- Subgroup (optional) - whether the user wants to further categorize (it should show the existing subgroups such that the user doesnt have to type it out each time they can just click, or type if they're creating a new one)





Reoccuring transactions
- should have toggle whether its an automatic or manual one
- reminder should be customizable






Other features:
- receipt scanner
- calculator with exchange rate
- inflation adjustment