struct S { _Alignas(16) char c; };
typedef struct S St;
_Alignas(8) St st;
_Alignas(8) struct S su;
