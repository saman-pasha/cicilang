const char *s = R"(one
/* two /* three
'ab' "\q" ??)
)";
int n = 'ab';
int main() { return n != 0 && s; }
