*&---------------------------------------------------------------------*
*& Report ZAM_OOP_INTRO_CLASSBUILDER
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_OOP_INTRO_CLASSBUILDER.

data(ob_account) = new zam_bankaccount(
  accountnum  = '30278'
  accountname = 'Deadshot Io.'
).

write:/ 'Your current balance is: ', ob_account->check_balance( ).

ob_account->deposit_cash( amount = '75000.00' ).

write:/ 'Your current balance is: ', ob_account->check_balance( ).

data: acc type string,
      nmm type string.

ob_account->check_account(
  IMPORTING
    ret_account = acc
    ret_accountname = nmm
).

write:/ 'Your account number is: ', acc.
write:/ 'Your account name is: ', nmm.

ob_account->ZAM_TEST1~DISPLAYNOTIFICATION( ).

" ---- Changing: ADD_INTEREST ----
data(lv_bal) = ob_account->check_balance( ).
write:/ 'Balance before interest: ', lv_bal.

ob_account->add_interest(
  EXPORTING
    rate    = '5'
  CHANGING
    cv_balance = lv_bal
).
write:/ 'Balance after 5% interest: ', lv_bal.
write:/ 'Balance stored in object: ', ob_account->check_balance( ).

" rate of 0 should change nothing
ob_account->add_interest(
  EXPORTING
    rate    = '0'
  CHANGING
    cv_balance = lv_bal
).
write:/ 'After 0% rate: ', lv_bal.

" ---- Returning: CHECK_ACCOUNT_CLASS ----
write:/ 'Account class: ', ob_account->check_account_class( ).

ob_account->deposit_cash( amount = '5000' ).
write:/ 'Balance now: ', ob_account->check_balance( ).
write:/ 'Account class: ', ob_account->check_account_class( ).

if ob_account->check_account_class( ) = 'RICH'.
  write:/ 'Eligible for premium services'.
endif.
