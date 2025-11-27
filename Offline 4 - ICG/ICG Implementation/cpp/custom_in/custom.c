int f(int x)
{
       return x+1;
}

int y(int x)
{
       return f(x) + 1;
}

int main()
{
       int a;
       a=1;
       a=y(a);
       println(a);
       return 0;
}