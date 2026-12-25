static void hl(void) { int *p = malloc(4); *p = 1; }
int hu(void) { hl(); return 1; }
