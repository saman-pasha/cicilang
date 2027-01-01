namespace n { int v = 2; }
int main() { double v = 0.5; auto & w = n::v; w = 8; auto && z = n::v; z++; }
