/* main's declarations, each clang's words (1.6.214; C17 5.1.2.2.1) */
static
int main(int argc, char *argv[], char *envp[]);
static int main(int argc, char *argv[], char **envp) { return argc; }
