// a handler's parameter hides an outer local in a lambda's body and in a local class's (1.6.219)
extern "C" int printf(const char *, ...); int g1(int p) { auto l = [] { try { throw 1; } catch (int p) { return p; } }; return l() + p; }
int g2(int p) { auto l = [&] { try { throw 1; } catch (int p) { return p; } return 0; }; return l() * 10 + sizeof(l); }
int g3(int p) { struct L { int g() { try { throw 1; } catch (int p) { return p; } } }; return L().g() + p; }
int main() { printf("%d %d %d\n", g1(2), g2(2), g3(2)); }
