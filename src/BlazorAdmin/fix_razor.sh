#!/bin/bash
# Save this as fix_razor.sh in your BlazorAdmin directory

# Backup original files
cp Pages/Reports.razor Pages/Reports.razor.backup
cp Pages/Accounts.razor Pages/Accounts.razor.backup
cp Pages/FraudDetection.razor Pages/FraudDetection.razor.backup

# Fix Reports.razor
sed -i 's/@onclick="() => UseTemplate("financial")"/@onclick="@(() => UseTemplate("financial"))"/g' Pages/Reports.razor
sed -i 's/@onclick="() => UseTemplate("transaction")"/@onclick="@(() => UseTemplate("transaction"))"/g' Pages/Reports.razor
sed -i 's/@onclick="() => UseTemplate("customer")"/@onclick="@(() => UseTemplate("customer"))"/g' Pages/Reports.razor

# Fix Accounts.razor
sed -i 's/@onclick="ViewAccount"/@onclick="@(() => ViewAccount(account.AccountNumber))"/g' Pages/Accounts.razor
sed -i 's/@onclick="EditAccount"/@onclick="@(() => EditAccount(account.AccountNumber))"/g' Pages/Accounts.razor
sed -i 's/@onclick="SuspendAccount"/@onclick="@(() => SuspendAccount(account.AccountNumber))"/g' Pages/Accounts.razor
sed -i 's/@onclick="ApproveAccount"/@onclick="@(() => ApproveAccount(account.AccountNumber))"/g' Pages/Accounts.razor
sed -i 's/@onclick="ActivateAccount"/@onclick="@(() => ActivateAccount(account.AccountNumber))"/g' Pages/Accounts.razor

# Fix FraudDetection.razor
sed -i 's/@onclick="ReviewAlert"/@onclick="@(() => ReviewAlert(alert.Id))"/g' Pages/FraudDetection.razor
sed -i 's/@onclick="ApproveTransaction"/@onclick="@(() => ApproveTransaction(alert.Id))"/g' Pages/FraudDetection.razor
sed -i 's/@onclick="BlockTransaction"/@onclick="@(() => BlockTransaction(alert.Id))"/g' Pages/FraudDetection.razor

echo "Fixes applied. Now try building again:"
echo "dotnet build"