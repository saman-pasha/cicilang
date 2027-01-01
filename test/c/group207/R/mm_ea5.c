int b(void) { int (*p)(int) = late; return p(3) + late(2); }
int late(int x) { return x; }
