/* #embed's parameters as clang reads them (1.6.218; C23 6.10.4) */
int a[] = {
#embed "emb1.txt" foo(1)
};
int b[] = { 1,
#embed "emb1.txt" limit(1) limit(2)
};
int c[] = {
#embed "emb1.txt" limit(-1)
};
int d[] = {
#embed "emb1.txt" limit 1
};
int e[] = {
#embed "emb1.txt" prefix(1])
};
int f[] = {
#embed "emb1.txt" vendor::(1)
};
int g[] = {
#embed "emb1.txt" prefix((1{))
};
int h[] = {
#embed "emb1.txt" limit(defined(X))
};
int i[] = {
#embed "emb1.txt" 12
};
int j[] = {
#embed ""
};
int k[] = {
#embed emb1
};
int l[] = {
#embed "emb1.txt" suffix(1
};
int m = zz;
