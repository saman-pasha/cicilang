// an assertion that fails at file scope before any function (1.6.196)
static_assert(sizeof(int) == 8, "x");
static signed char c = 300;
int main() { return 0; }
