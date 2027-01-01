// ... through a local reference to a global pointer
static int *g;
static void set() { int x = 42; int *&r = g; r = &x; }
int main() { set(); return *g; }
