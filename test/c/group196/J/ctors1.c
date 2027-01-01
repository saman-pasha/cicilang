__attribute__((constructor("a"))) void f1(void) {}
__attribute__((constructor(1.5))) void f3(void) {}
__attribute__((constructor(70000))) void f4(void) {}
__attribute__((destructor(1, 2))) void f2(void) {}
