int (*fp)() = []() { return 4; };
int (*fq)(int) = [](int k) { return k + 4; };
int main() { return fp() + fq(1); }
