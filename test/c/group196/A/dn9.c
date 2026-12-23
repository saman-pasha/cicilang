/* a function that a block declares is the file's (1.6.204; C17 6.2.2/5, 6.7/4) */
int h(int k) { return k; }
void a(void) { { int h(int); } { int h(void); } }
void b(void) { int w(int); extern double h(int); }
