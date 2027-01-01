namespace n { int v = 2; }
int main() { struct { int a; } v = { }; auto & w = n::v; w = 8; auto && z = n::v; z++; const auto & q = n::v; }
