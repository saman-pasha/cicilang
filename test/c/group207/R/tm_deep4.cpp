auto f = [](auto self, auto x) -> int { return self(self, &x); };
int main() { return f(f, 1); }
