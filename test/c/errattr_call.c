void bad(void) __attribute__((error("no")));
int main(void) { bad(); return 0; }
