int main(void) { int k = 1; int s = sizeof(k || 1); return s + (int)sizeof(sizeof(k && 3)); }
