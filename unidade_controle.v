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

Module Name: unidade_controle
Language: Verilog-2001
Descrição: Unidade de Controle sequencial baseada em FSM de 5 estados. Gerencia
           a captura passo a passo dos operandos A e B, do código de operação
           (OP) a partir das chaves SW[2:0] e controla a liberação do resultado
           nos LEDs a cada pulso válido do botão.
Finalidade: Projeto Final da disciplina GRUARQC.
*******************************************************************************/

module unidade_controle (
    input  wire       clk,      // Clock do sistema (50 MHz)
    input  wire       pb_toque, // Pulso de avanço de estado (1 ciclo de clock)
    input  wire [2:0] sw,       // Chaves deslizantes SW[2:0] para entrada de dados
    output reg  [2:0] reg_A,    // Registrador do operando A (3 bits)
    output reg  [2:0] reg_B,    // Registrador do operando B (3 bits)
    output reg  [2:0] reg_OP,   // Registrador do código da operação (3 bits)
    output reg        exibir    // Sinal de habilitação da saída nos LEDs (1 = ativo)
);

    // ------------------------------------------------------------------------
    // 1. Codificação dos Estados da FSM
    // ------------------------------------------------------------------------
    // Cada estado define a ação executada no próximo pulso de pb_toque
    localparam [2:0] ESTADO_LIMPAR     = 3'd0; // 1º toque: zera registradores e apaga LEDs
    localparam [2:0] ESTADO_CARREGA_A  = 3'd1; // 2º toque: captura operando A de SW[2:0]
    localparam [2:0] ESTADO_CARREGA_B  = 3'd2; // 3º toque: captura operando B de SW[2:0]
    localparam [2:0] ESTADO_CARREGA_OP = 3'd3; // 4º toque: captura código OP de SW[2:0]
    localparam [2:0] ESTADO_EXECUTA    = 3'd4; // 5º toque: habilita exibição do resultado

    // Registrador de estado atual
    reg [2:0] estado_atual = ESTADO_LIMPAR;

    // ------------------------------------------------------------------------
    // 2. Inicialização dos Registradores de Saída
    // ------------------------------------------------------------------------
    initial begin
        reg_A  = 3'b000;
        reg_B  = 3'b000;
        reg_OP = 3'b000;
        exibir = 1'b0;
    end

    // ------------------------------------------------------------------------
    // 3. Lógica Sequencial: Transição de Estados e Carga de Registradores
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if (pb_toque) begin
            case (estado_atual)
                ESTADO_LIMPAR: begin
                    reg_A        <= 3'b000;
                    reg_B        <= 3'b000;
                    reg_OP       <= 3'b000;
                    exibir       <= 1'b0;
                    estado_atual <= ESTADO_CARREGA_A;
                end

                ESTADO_CARREGA_A: begin
                    reg_A        <= sw;
                    estado_atual <= ESTADO_CARREGA_B;
                end

                ESTADO_CARREGA_B: begin
                    reg_B        <= sw;
                    estado_atual <= ESTADO_CARREGA_OP;
                end

                ESTADO_CARREGA_OP: begin
                    reg_OP       <= sw;
                    estado_atual <= ESTADO_EXECUTA;
                end

                ESTADO_EXECUTA: begin
                    // Libera os LEDs; o próximo toque reiniciará o ciclo em ESTADO_LIMPAR
                    exibir       <= 1'b1;
                    estado_atual <= ESTADO_LIMPAR;
                end

                default: begin
                    // Recuperação segura caso a FSM entre em estado não mapeado
                    reg_A        <= 3'b000;
                    reg_B        <= 3'b000;
                    reg_OP       <= 3'b000;
                    exibir       <= 1'b0;
                    estado_atual <= ESTADO_LIMPAR;
                end
            endcase
        end
    end

endmodule