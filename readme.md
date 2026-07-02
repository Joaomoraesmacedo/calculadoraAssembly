# Calculadora em Assembly x86-64

Este projeto consiste em uma calculadora desenvolvida em linguagem Assembly x86-64 (GAS) para Linux.

## Como instalar o GCC (caso não tenha)

Se o seu sistema ainda não tiver o GCC instalado, você pode instalá-lo utilizando o gerenciador de pacotes do seu terminal Linux:

No Ubuntu / Debian / Linux Mint:

* sudo apt update
* sudo apt install gcc


No Fedora / RHEL:

* sudo dnf install gcc



## Como compilar

Coloque ambos os arquivos (main.s e funcoes.s) na mesma pasta. 
Para compilar o código utilizando o GCC, execute o comando abaixo no terminal:

* gcc -no-pie -g main.s funcoes.s -o calculadora

## Como executar

Após gerar o executável, execute o programa com o comando:

* ./calculadora


## Como utilizar

Por funcionar como um REPL, o programa lê a expressão enviada, processa o cálculo, exibe o resultado e retorna imediatamente para o prompt aguardando uma nova instrução.
As expressões devem ser digitadas em uma única linha e totalmente juntas, sem qualquer espaço em branco entre os operandos e os operadores (exemplo: 3+3).

* Para encerrar o programa, digite s ou sair e pressione Enter.
* Pressionar Enter com a linha vazia reinicia o prompt ">>> ".

## Operações Disponíveis

### Dois Operandos (Formato: Numero1 -> Simbolo -> Numero2)

* Soma (+): 3+3
* Subtracao (-): 10-5
* Multiplicacao (*): 4*2
* Divisao (/): 10/2
* Potencia (^): 2^3
* Logaritmo (l): 8l2 (Calcula o logaritmo de 8 na base 2)
* Combinacao (c): 5c2
* Arranjo (a): 5a2

### Um Operando (Formato: Numero -> Simbolo)

* Fatorial (!): 5!
* Raiz Quadrada (r): 9r
* Inverso (i): 2i (Calcula 1 dividido por 2)
* Proximo Primo (p): 5p (Encontra o proximo numero primo maior ou igual a 5)