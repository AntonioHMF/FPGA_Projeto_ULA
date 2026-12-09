/*******************************************************************************
IFSP - Campus Guarulhos
Curso: Engenharia de Computação
Disciplina: GRUARQC - Arquitetura de Computadores na Engenharia 2026
Professores: Prof. Robson Lopes e Prof. Rogério D. Dantas
--------------------------------------------------------------------------------
Nome do Desenvolvedor: Naiany Evelyn Lima Sobral
RA do Aluno: GU3054845
Data: 04/12/2026
--------------------------------------------------------------------------------
Nome do Desenvolvedor: Antonio Henrique Monteiro de Freitas
RA do Aluno: GU3053946
Data: 04/12/2026
--------------------------------------------------------------------------------
Nome do Desenvolvedor: Fabio Henrique Baptista Lopes
RA do Aluno: GU3055302
Data: 04/12/2026

Module Name: nucleo_ula
Language: Verilog-2001
Descrição: Núcleo combinacional puro da ULA de 3 bits. Executa operações
           aritméticas (adição, subtração em módulo com sinalizador negativo,
           multiplicação e divisão inteira com proteção contra divisor zero)
           e operações lógicas bit a bit (AND, OR, XOR e reservado), gerando
           saída de 6 bits e as flags ZERO, NEGATIVO e OVERFLOW.
Finalidade: Projeto Final da disciplina GRUARQC.
*******************************************************************************/

module nucleo_ula (
    input  wire [2:0] A,         // Operando A (sem sinal, faixa 0 a 7)
    input  wire [2:0] B,         // Operando B (sem sinal, faixa 0 a 7)
    input  wire [2:0] OP,        // Código seletor da operação (3 bits)
    output reg  [5:0] resultado, // Resultado da operação (6 bits, suporta até 7*7=49)
    output wire       zero,      // Flag ZERO: 1 quando resultado == 0
    output reg        negativo,  // Flag NEGATIVO: 1 quando A < B na subtração
    output reg        overflow   // Flag OVERFLOW: 1 quando resultado > 7 ou B == 0 na divisão
);

    // ------------------------------------------------------------------------
    // 1. Tabela de Códigos de Operação (OP)
    // ------------------------------------------------------------------------
    localparam [2:0] OP_ADD = 3'b000; // Adição: A + B
    localparam [2:0] OP_SUB = 3'b001; // Subtração: |A - B| com flag negativo
    localparam [2:0] OP_MUL = 3'b010; // Multiplicação: A * B
    localparam [2:0] OP_DIV = 3'b011; // Divisão inteira: A / B (com proteção B == 0)
    localparam [2:0] OP_AND = 3'b100; // Lógica AND bit a bit: A & B
    localparam [2:0] OP_OR  = 3'b101; // Lógica OR bit a bit: A | B
    localparam [2:0] OP_XOR = 3'b110; // Lógica XOR bit a bit: A ^ B
    localparam [2:0] OP_RES = 3'b111; // Código reservado (saída zerada)

    // ------------------------------------------------------------------------
    // 2. Extensão de Largura dos Operandos
    // ------------------------------------------------------------------------
    // Extensão sem sinal de 3 para 6 bits para evitar truncamento antes da comparação
    wire [5:0] A_ext = {3'b000, A};
    wire [5:0] B_ext = {3'b000, B};

    // ------------------------------------------------------------------------
    // 3. Lógica Combinacional das Operações e Flags
    // ------------------------------------------------------------------------
    always @(*) begin
        // Valores padrão em todas as atribuições para evitar inferência de latches
        resultado = 6'd0;
        negativo  = 1'b0;
        overflow  = 1'b0;

        case (OP)
            OP_ADD: begin
                resultado = A_ext + B_ext;
                overflow  = (resultado > 6'd7); // Indica excedente da faixa de 3 bits
            end

            OP_SUB: begin
                if (A < B) begin
                    // Resultado negativo: apresenta magnitude (B - A) e sinaliza flag
                    resultado = B_ext - A_ext;
                    negativo  = 1'b1;
                end else begin
                    resultado = A_ext - B_ext;
                    negativo  = 1'b0;
                end
            end

            OP_MUL: begin
                resultado = A_ext * B_ext;
                overflow  = (resultado > 6'd7); // Indica excedente da faixa de 3 bits
            end

            OP_DIV: begin
                if (B == 3'b000) begin
                    // Proteção contra divisão por zero
                    resultado = 6'd0;
                    overflow  = 1'b1; // Sinaliza operação inválida/erro
                end else begin
                    resultado = A_ext / B_ext;
                end
            end

            OP_AND: begin
                resultado = {3'b000, (A & B)};
            end

            OP_OR: begin
                resultado = {3'b000, (A | B)};
            end

            OP_XOR: begin
                resultado = {3'b000, (A ^ B)};
            end

            OP_RES: begin
                resultado = 6'd0;
            end

            default: begin
                resultado = 6'd0;
            end
        endcase
    end

    // ------------------------------------------------------------------------
    // 4. Cálculo da Flag ZERO
    // ------------------------------------------------------------------------
    assign zero = (resultado == 6'd0);

endmodule