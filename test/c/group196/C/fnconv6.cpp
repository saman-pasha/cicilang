int __attribute__((ms_abi)) f(int); typedef int (__attribute__((ms_abi)) *msp)(int); msp p = f; 
int g(int); struct S { int (*a)(int); } o = { g }; 
