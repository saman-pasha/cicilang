#define STR(x) #x
int main() { const char *s = STR(''); return s[0] != '\''; }
