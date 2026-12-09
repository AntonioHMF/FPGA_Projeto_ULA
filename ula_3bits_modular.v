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

Module Name: ula_3bits
Language: Verilog-2001
Descrição: Módulo Top-Level estrutural da ULA de 3 bits para a placa FPGA
           DE1-SoC. Interconecta o condicionador de botão (debounce_pulso),
           a máquina de estados de controle (unidade_controle) e o núcleo
           aritmético-lógico (nucleo_ula), mapeando resultado e flags aos LEDs.
Finalidade: Projeto Final da disciplina GRUARQC.
*******************************************************************************/

module ula_3bits_modular #(
    // Repassa o tempo de debounce (~20 ms a 50 MHz) para o submódulo de entrada
    parameter [19:0] DEBOUNCE_MAX = 20'd1_000_000
) (
    input  wire       CLOCK_50, // Clock interno de 50 MHz da placa DE1-SoC
    input  wire [2:0] SW,       // Chaves deslizantes SW[2:0] para entrada de A, B e OP
    input  wire [0:0] KEY,      // Push Button KEY[0] (PB0 - ativo em nível lógico 0)
    output wire [9:0] LEDR      // LEDs vermelhos da placa (LEDR[8:0] utilizados)
);

    // ------------------------------------------------------------------------
    // 1. Fios Internos de Interconexão entre Submódulos
    // ------------------------------------------------------------------------
    wire       pb_toque;     // Pulso filtrado do botão KEY[0]
    wire [2:0] reg_A;        // Operando A armazenado pela FSM
    wire [2:0] reg_B;        // Operando B armazenado pela FSM
    wire [2:0] reg_OP;       // Código da operação armazenado pela FSM
    wire       exibir;       // Habilitação de exibição nos LEDs

    wire [5:0] ula_result;   // Resultado calculado pelo núcleo da ULA
    wire       ula_zero;     // Flag ZERO gerada pelo núcleo da ULA
    wire       ula_neg;      // Flag NEGATIVO gerada pelo núcleo da ULA
    wire       ula_overflow; // Flag OVERFLOW gerada pelo núcleo da ULA

    // ------------------------------------------------------------------------
    // 2. Instanciação dos Submódulos
    // ------------------------------------------------------------------------

    // Bloco 1: Sincronização e filtro anti-ruído do push button
    debounce_pulso #(
        .DEBOUNCE_MAX(DEBOUNCE_MAX)
    ) u_debounce (
        .clk   (CLOCK_50),
        .btn_n (KEY[0]),
        .pulso (pb_toque)
    );

    // Bloco 2: Máquina de estados e registradores de entrada
    unidade_controle u_ctrl (
        .clk      (CLOCK_50),
        .pb_toque (pb_toque),
        .sw       (SW),
        .reg_A    (reg_A),
        .reg_B    (reg_B),
        .reg_OP   (reg_OP),
        .exibir   (exibir)
    );

    // Bloco 3: Núcleo combinacional aritmético e lógico
    nucleo_ula u_ula (
        .A         (reg_A),
        .B         (reg_B),
        .OP        (reg_OP),
        .resultado (ula_result),
        .zero      (ula_zero),
        .negativo  (ula_neg),
        .overflow  (ula_overflow)
    );

    // ------------------------------------------------------------------------
    // 3. Multiplexação e Mapeamento das Saídas para os LEDs da DE1-SoC
    // ------------------------------------------------------------------------
    // Os LEDs permanecem apagados durante o carregamento e acendem no 5º toque (exibir = 1)
    assign LEDR[5:0] = exibir ? ula_result   : 6'b000000; // RESULT[5:0]
    assign LEDR[6]   = exibir ? ula_zero     : 1'b0;      // LED_ZERO
    assign LEDR[7]   = exibir ? ula_neg      : 1'b0;      // LED_NEG
    assign LEDR[8]   = exibir ? ula_overflow : 1'b0;      // LED_OVERFLOW
    assign LEDR[9]   = 1'b0;                              // LED não utilizado mantido apagado

endmodule