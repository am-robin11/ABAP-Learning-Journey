class ZCL_BANKACCOUNT definition
  public
  final
  create public .

public section.

  interfaces ZIF_TEST1 .

  methods CONSTRUCTOR
    importing
      !ACCOUNTNUM type STRING
      !ACCOUNTNAME type STRING .
  methods DEPOSIT_CASH
    importing
      !AMOUNT type S_DISTANCE .
  methods CHECK_BALANCE
    returning
      value(CURRENT_BALANCE) type S_DISTANCE .
  methods CHECK_ACCOUNT
    exporting
      !RET_ACCOUNT type STRING .
protected section.
private section.

  data ACCOUNTNUMBER type STRING .
  data ACCOUNTHOLDER type STRING .
  data BALANCE type S_DISTANCE .
ENDCLASS.



CLASS ZCL_BANKACCOUNT IMPLEMENTATION.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_BANKACCOUNT->CHECK_ACCOUNT
* +-------------------------------------------------------------------------------------------------+
* | [<---] RET_ACCOUNT                    TYPE        STRING
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method CHECK_ACCOUNT.

    RET_ACCOUNT = me->accountnumber.

  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_BANKACCOUNT->CHECK_BALANCE
* +-------------------------------------------------------------------------------------------------+
* | [<-()] CURRENT_BALANCE                TYPE        S_DISTANCE
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method CHECK_BALANCE.

    CURRENT_BALANCE = me->balance.

  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_BANKACCOUNT->CONSTRUCTOR
* +-------------------------------------------------------------------------------------------------+
* | [--->] ACCOUNTNUM                     TYPE        STRING
* | [--->] ACCOUNTNAME                    TYPE        STRING
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method CONSTRUCTOR.

    me->accountnumber = accountnum.
    me->accountholder = accountname.
    me->balance = '0.0'.

  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_BANKACCOUNT->DEPOSIT_CASH
* +-------------------------------------------------------------------------------------------------+
* | [--->] AMOUNT                         TYPE        S_DISTANCE
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method DEPOSIT_CASH.

    if amount gt '0.0'.

      me->balance = me->balance + amount.

    endif.

  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_BANKACCOUNT->ZIF_TEST1~DISPLAYNOTIFICATION
* +-------------------------------------------------------------------------------------------------+
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method ZIF_TEST1~DISPLAYNOTIFICATION.

    write:/ 'your account is okay'.

  endmethod.
ENDCLASS.
