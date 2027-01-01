#pragma once
#define HS(x) #x
#define HM(x) _Pragma(HS(message(x)))
_Pragma("message(\"in h\")")
HM("h mac")
int h;
