int a1(int) __attribute__((minsize));
int a1(int) __attribute__((sysv_abi));
int a1(int) __attribute__((vectorcall));
int a2(int) __attribute__((ms_abi));
int a2(int) __attribute__((unused));
int a2(int) __attribute__((regcall));
int a3(int a) { return a; }
int a3(int) __attribute__((no_caller_saved_registers));
int a4(int) __attribute__((regparm(2)));
int a4(int) __attribute__((regparm(3)));
int a4(int) __attribute__((regparm(2)));
int a5(int a) { return a; }
int a5(int) __attribute__((cold)), a6(int) __attribute__((cold));
int a6(int a) { return a; }
int a6(int) __attribute__((cold, unused));
extern int o1 __attribute__((availability(macos, introduced=10.4)));
extern int o1 __attribute__((unused));
int a7(int);
int a7(int) __attribute__((regparm(2)));
int a7(int) __attribute__((regparm(2)));
int a7(int) __attribute__((unused, no_caller_saved_registers));
