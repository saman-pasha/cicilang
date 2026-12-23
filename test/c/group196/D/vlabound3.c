int main(void) { int i = 1; int (*p)[i = 2] = 0; return sizeof(*p) != 8 || sizeof(int (*)[i = 3]) != 8 || i != 2 && i != 3; }
