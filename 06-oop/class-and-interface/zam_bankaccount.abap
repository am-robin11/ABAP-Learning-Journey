class ZAM_BANKACCOUNT definition
  public
  final
  create public .

public section.

  interfaces ZAM_TEST1 .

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
      !RET_ACCOUNT type STRING
      !RET_ACCOUNTNAME type STRING .
  methods ADD_INTEREST
    importing
      !RATE type S_DISTANCE
    changing
      !CV_BALANCE type S_DISTANCE .
  methods CHECK_ACCOUNT_CLASS
    returning
      value(RV_CLASS) type STRING .
protected section.
private section.

  data ACCOUNTNUMBER type STRING .
  data ACCOUNTHOLDER type STRING .
  data BALANCE type S_DISTANCE .
ENDCLASS.



CLASS ZAM_BANKACCOUNT IMPLEMENTATION.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZAM_BANKACCOUNT->ADD_INTEREST
* +-------------------------------------------------------------------------------------------------+
* | [--->] RATE                           TYPE        S_DISTANCE
* | [<-->] CV_BALANCE                     TYPE        S_DISTANCE
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method ADD_INTEREST.

if rate > 0.
  cv_balance = balance + ( balance * rate / 100 ).
endif.


  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZAM_BANKACCOUNT->CHECK_ACCOUNT
* +-------------------------------------------------------------------------------------------------+
* | [<---] RET_ACCOUNT                    TYPE        STRING
* | [<---] RET_ACCOUNTNAME                TYPE        STRING
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method CHECK_ACCOUNT.

        RET_ACCOUNT = me->accountnumber.
        RET_ACCOUNTNAME = me->accountholder.

  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZAM_BANKACCOUNT->CHECK_ACCOUNT_CLASS
* +-------------------------------------------------------------------------------------------------+
* | [<-()] RV_CLASS                       TYPE        STRING
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method CHECK_ACCOUNT_CLASS.
    " CHECK_ACCOUNT_CLASS
if me->balance < 1000.
  rv_class = 'LOW'.
elseif me->balance < 5000.
  rv_class = 'DECENT'.
else.
  rv_class = 'RICH'.
endif.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZAM_BANKACCOUNT->CHECK_BALANCE
* +-------------------------------------------------------------------------------------------------+
* | [<-()] CURRENT_BALANCE                TYPE        S_DISTANCE
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method CHECK_BALANCE.
        CURRENT_BALANCE = me->balance.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZAM_BANKACCOUNT->CONSTRUCTOR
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
* | Instance Public Method ZAM_BANKACCOUNT->DEPOSIT_CASH
* +-------------------------------------------------------------------------------------------------+
* | [--->] AMOUNT                         TYPE        S_DISTANCE
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method DEPOSIT_CASH.

    if amount gt '0.0'.

      me->balance = me->balance + amount.

    endif.

  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZAM_BANKACCOUNT->ZAM_TEST1~DISPLAYNOTIFICATION
* +-------------------------------------------------------------------------------------------------+
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method ZAM_TEST1~DISPLAYNOTIFICATION.
        write:/ 'Your account Status: Okay'.
  endmethod.
ENDCLASS.
