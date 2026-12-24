typedef int I; typedef int *IP; void t(I); void t2(IP); double d; double *dp;
int main() { t2(dp); t2(&d); }
