.section .data
    # Constantes e mensagens de interface
    um_float:      .double 1.0
    msg_prompt:    .asciz ">>> "
    msg_nl:        .asciz "\n"
    
    # Mensagens de erro
    msg_err_div0:  .asciz "Erro: Nao e possivel realizar a operacao (Divisao por zero)!\n"
    msg_err_int:   .asciz "Erro: Os operandos devem ser inteiros e nao-negativos!\n"
    msg_err_neg:   .asciz "Erro: O operando nao pode ser negativo para esta operacao!\n"
    msg_err_nr:    .asciz "Erro: O primeiro operando (n) deve ser maior ou igual ao segundo (r)!\n"
    msg_err_log:   .asciz "Erro: O logaritmando deve ser > 0 e a base deve ser > 0 e diferente de 1!\n"
    msg_err_op:    .asciz "Erro: Operacao nao reconhecida ou erro de digitacao!\n"

.section .bss
    .comm buffer_in, 64
    .comm buffer_op1, 32
    .comm buffer_op2, 32
    .comm operacao, 2
    .comm buffer_out, 64

.section .text
    .global main

main:
    pushq %rbp
    movq %rsp, %rbp

loop_principal:
    # Imprime o prompt ">>>"
    movq $msg_prompt, %rdi
    call imprimir_string

    # Lê a string digitada pelo usuário

    movq $buffer_in, %rdi
    mov $64, %rsi
    call ler_string

    # Verifica saída ou linha vazia

    movq $buffer_in, %rsi
    movb (%rsi), %al
    
    cmpb $10, %al          # Enter (linha vazia)
    je loop_principal
    
    cmpb $115, %al         # Letra 's' (sair)
    je fim_programa

    movq $buffer_op1, %rdi       

analisar_op1:
    movb (%rsi), %al             
    cmpb $32, %al          # Ignora espaços em branco
    je pula_char1
    
    cmpb $46, %al          # Se for ponto decimal
    je copia_op1
    
    cmpb $45, %al          # É o sinal de menos '-'?
    jne verifica_numero          
    
    movq $buffer_op1, %r8
    cmpq %r8, %rdi         
    je copia_op1           

verifica_numero:
    # Se não for número nem ponto, é operador matemático
    cmpb $48, %al                
    jl achou_operacao
    cmpb $57, %al                
    jg achou_operacao

copia_op1:
    # Copia o dígito para o buffer do OP1
    movb %al, (%rdi)             
    inc %rdi                     

pula_char1:
    # Avança para o próximo caractere do texto original
    inc %rsi                     
    jmp analisar_op1           

achou_operacao:
    # Guarda o operador e isola o OP1 com um terminador 
    movb $0, (%rdi)              
    movq $operacao, %rdi         
    movb %al, (%rdi)             
    movb $0, 1(%rdi)             
    inc %rsi                     
    
    # Prepara para extrair o segundo número
    movq $buffer_op2, %rdi       

analisar_op2:
    # Copia o restante da linha para o OP2 até achar um Enter ou Zero
    movb (%rsi), %al             
    cmpb $10, %al                
    je fim_analise
    cmpb $13, %al                
    je pula_char2
    cmpb $32, %al                
    je pula_char2
    cmpb $0, %al                 
    je fim_analise

    movb %al, (%rdi)             
    inc %rdi

pula_char2:
    inc %rsi
    jmp analisar_op2

fim_analise:
    movb $0, (%rdi)              

    movq $buffer_op1, %rdi       
    call string_para_float
    movsd %xmm0, %xmm5           # OP1 fica no xmm5

    # Verifica se é uma operação de apena um número 
    movq $operacao, %rbx         
    movb (%rbx), %al             

    cmpb $33, %al          # '!' (Fatorial)
    je valida_fatorial
    cmpb $114, %al         # 'r' (Raiz)
    je valida_raiz
    cmpb $105, %al         # 'i' (Inverso)
    je valida_inverso
    cmpb $112, %al         # 'p' (Primo)
    je valida_primo

    # Converte o OP2 
    movq $buffer_op2, %rdi       
    call string_para_float
    movsd %xmm0, %xmm6           # OP2 fica no xmm6

    # Encaminha para a operação matemática correta
    movq $operacao, %rbx         
    movb (%rbx), %al             

    cmpb $43, %al          # '+'
    je chama_soma
    cmpb $45, %al          # '-'
    je chama_subtracao
    cmpb $42, %al          # '*'
    je chama_multiplicacao
    cmpb $47, %al          # '/'
    je valida_divisao
    cmpb $94, %al          # '^'
    je chama_potencia
    cmpb $108, %al         # 'l' (Logaritmo)
    je valida_logaritmo
    cmpb $99, %al          # 'c' (Combinação)
    je valida_comb_arr
    cmpb $97, %al          # 'a' (Arranjo)
    je valida_comb_arr

    jmp erro_op


# VALIDAÇÕES

valida_divisao:
    # Garante que não dividiremos por zero
    xorpd %xmm7, %xmm7            
    ucomisd %xmm7, %xmm6         
    je erro_div0                
    call op_divisao
    jmp fim_calculo

valida_fatorial:
    # Garante que é positivo e inteiro
    xorpd %xmm7, %xmm7            
    ucomisd %xmm7, %xmm5
    jb erro_int                 
    
    cvttsd2si %xmm5, %eax
    cvtsi2sd %eax, %xmm7
    ucomisd %xmm7, %xmm5
    jne erro_int                
    
    call op_fatorial
    jmp fim_calculo

valida_raiz:
    # Garante que não fazemos raiz de número negativo
    xorpd %xmm7, %xmm7            
    ucomisd %xmm7, %xmm5
    jb erro_negativo            
    call op_raiz
    jmp fim_calculo

valida_inverso:
    # Garante que OP1 não é zero (1 / 0)
    xorpd %xmm7, %xmm7
    ucomisd %xmm7, %xmm5
    je erro_div0
    call op_inverso
    jmp fim_calculo

valida_primo:
    call op_primo
    jmp fim_calculo

chama_potencia:
    call op_potencia
    jmp fim_calculo

valida_logaritmo:
    # Garante logaritmando > 0 e base > 0 e base != 1
    xorpd %xmm7, %xmm7
    ucomisd %xmm7, %xmm5
    jbe erro_log                
    ucomisd %xmm7, %xmm6
    jbe erro_log                
    movsd um_float, %xmm7
    ucomisd %xmm7, %xmm6
    je erro_log                 
    
    call op_logaritmo
    jmp fim_calculo

valida_comb_arr:
    # Valida N e R (positivos, inteiros e N >= R)
    movzbl %al, %r11d            
    xorpd %xmm7, %xmm7
    
    ucomisd %xmm7, %xmm5
    jb erro_int
    cvttsd2si %xmm5, %eax
    cvtsi2sd %eax, %xmm7
    ucomisd %xmm7, %xmm5
    jne erro_int
    
    xorpd %xmm7, %xmm7
    ucomisd %xmm7, %xmm6
    jb erro_int
    cvttsd2si %xmm6, %eax
    cvtsi2sd %eax, %xmm7
    ucomisd %xmm7, %xmm6
    jne erro_int
    
    ucomisd %xmm6, %xmm5
    jb erro_nr
    
    cmpl $99, %r11d        
    je chama_combinacao
    
    call op_arranjo
    jmp fim_calculo
    

# CHAMADAS DIRETAS 


chama_combinacao:
    call op_combinacao
    jmp fim_calculo

chama_soma:          
    call op_soma
    jmp fim_calculo

chama_subtracao:     
    call op_subtracao
    jmp fim_calculo

chama_multiplicacao: 
    call op_multiplicacao
    jmp fim_calculo

# TRATAMENTO DE ERROS 

erro_div0:     
    movq $msg_err_div0, %rdi
    call imprimir_string
    jmp loop_principal

erro_int:      
    movq $msg_err_int, %rdi
    call imprimir_string
    jmp loop_principal

erro_negativo: 
    movq $msg_err_neg, %rdi
    call imprimir_string
    jmp loop_principal

erro_nr:       
    movq $msg_err_nr, %rdi
    call imprimir_string
    jmp loop_principal

erro_log:      
    movq $msg_err_log, %rdi
    call imprimir_string
    jmp loop_principal

erro_op:       
    movq $msg_err_op, %rdi
    call imprimir_string
    jmp loop_principal




fim_calculo:
    # Pega o resultado (xmm0), converte para string e imprime
    movsd %xmm5, %xmm0
    movq $buffer_out, %rdi
    call float_para_string
    
    movq $buffer_out, %rdi
    call imprimir_string      
    
    movq $msg_nl, %rdi
    call imprimir_string      
    
    jmp loop_principal         

fim_programa:
    # Restaura pilha e finaliza
    movq %rbp, %rsp
    popq %rbp
    call sair_programa
    