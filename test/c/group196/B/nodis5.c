__attribute__((warn_unused_result)) int f(void);
int main(void) { f(), 1; if (1) f(); else f(); for (f(); 0; f()); (void)f(); 1 ? f() : f(); ({ f(); }); return 0; }
