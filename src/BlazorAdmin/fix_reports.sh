#!/bin/bash
# Fix Reports.razor - use single quotes inside lambda
sed -i 's/@onclick="() => UseTemplate("financial")"/@onclick="@(() => UseTemplate('\''financial'\''))"/g' Pages/Reports.razor
sed -i 's/@onclick="() => UseTemplate("transaction")"/@onclick="@(() => UseTemplate('\''transaction'\''))"/g' Pages/Reports.razor
sed -i 's/@onclick="() => UseTemplate("customer")"/@onclick="@(() => UseTemplate('\''customer'\''))"/g' Pages/Reports.razor

# If the above doesn't work, try a simpler approach
# sed -i 's/@onclick="() => UseTemplate("financial")"/@onclick="UseFinancialTemplate"/g' Pages/Reports.razor
# sed -i 's/@onclick="() => UseTemplate("transaction")"/@onclick="UseTransactionTemplate"/g' Pages/Reports.razor
# sed -i 's/@onclick="() => UseTemplate("customer")"/@onclick="UseCustomerTemplate"/g' Pages/Reports.razor
