// a local's address through a reference parameter
static void loc(const char *&r) { char b[4] = "abc"; r = b; }
int main() { const char *s = nullptr; loc(s); return 0; }
