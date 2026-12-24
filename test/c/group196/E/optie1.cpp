struct Q {}; int operator%(Q, int) { return 0; } int operator%(Q, long) { return 1; }
int op() { return Q() % 1.5; }
int main() { return 0; }
