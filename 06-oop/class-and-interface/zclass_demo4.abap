*&---------------------------------------------------------------------*
*& Report ZCLASS_DEMO4
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZCLASS_DEMO4.

data(ob_account) = new zcl_bankaccount(
  accountnum  = '123456'
  accountname = 'BJIT Ltd.'
).

write:/ 'Your current balance is: ', ob_account->check_balance( ).

ob_account->deposit_cash( amount = '1500.00' ).

write:/ 'Your current balance is: ', ob_account->check_balance( ).

data: acc type string.

ob_account->check_account(
  IMPORTING
    ret_account = acc
).

write:/ 'Your account info. is: ', acc.

ob_account->ZIF_TEST1~DISPLAYNOTIFICATION( ).
