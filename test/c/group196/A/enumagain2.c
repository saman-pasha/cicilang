/* ... with other values, and an enumerator after its block */
int gg(int x) { { enum K { L = 2 } k = L; x += k; } { enum K { L = 3 } k = L; x += k; } return x; }
int f(int x) { { enum K { L = 2 } k = L; x += k; } return x + L; }
int g(int x) { { enum K { L = 2 } k = L; x += k; } { enum K { L = 3 } k = L; x += k; } return x + L; }
