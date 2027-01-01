int f(void) { static int y = *&(int){1}; return y; }
