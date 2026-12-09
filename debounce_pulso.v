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

Module Name: debounce_pulso
Language: Verilog-2001
Descrição: Condicionador de sinal para push button ativo em nível baixo (KEY[0]).
           Realiza sincronização de dois estágios contra metaestabilidade, aplica
           filtro temporal (debounce) contra trepidação mecânica e gera um
           pulso único de 1 ciclo de clock na borda de descida.
Finalidade: Projeto Final da disciplina GRUARQC.
*******************************************************************************/

module debounce_pulso #(
    // Ciclos de espera do debounce (~20 ms a 50 MHz).
    // No testbench, este parâmetro é sobrescrito por um valor menor para agilizar a simulação.
    parameter [19:0] DEBOUNCE_MAX = 20'd1_000_000
) (
    input  wire clk,        // Clock do sistema (50 MHz na DE1-SoC)
    input  wire btn_n,      // Entrada assíncrona do botão (1 = solto, 0 = pressionado)
    output wire pulso       // Pulso síncrono de 1 ciclo de clock ao pressionar o botão
);

    // ------------------------------------------------------------------------
    // 1. Registradores Internos de Sincronização e Contagem
    // ------------------------------------------------------------------------
    reg [19:0] debounce_cnt = 20'd0; // Contador de estabilidade do sinal
    reg        pb_sync_0    = 1'b1;  // 1º estágio do sincronizador (captura assíncrona)
    reg        pb_sync_1    = 1'b1;  // 2º estágio do sincronizador (sinal sincronizado)
    reg        pb_stable    = 1'b1;  // Estado filtrado e estável do botão
    reg        pb_prev      = 1'b1;  // Estado estável no ciclo de clock anterior

    // ------------------------------------------------------------------------
    // 2. Lógica Sequencial: Sincronizador + Filtro Mecânico
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        // Sincronizador de 2 flip-flops para evitar metaestabilidade na entrada externa
        pb_sync_0 <= btn_n;
        pb_sync_1 <= pb_sync_0;

        // Verifica se a entrada sincronizada divergiu do estado estável atual
        if (pb_sync_1 == pb_stable) begin
            debounce_cnt <= 20'd0; // Sinal igual ao estável: reinicia contagem
        end else begin
            debounce_cnt <= debounce_cnt + 20'd1;

            // Confirma a mudança de estado somente após atingir DEBOUNCE_MAX ciclos
            if (debounce_cnt == DEBOUNCE_MAX) begin
                pb_stable    <= pb_sync_1;
                debounce_cnt <= 20'd0;
            end
        end

        // Armazena o estado estável anterior para detecção de transição
        pb_prev <= pb_stable;
    end

    // ------------------------------------------------------------------------
    // 3. Detector de Borda de Descida
    // ------------------------------------------------------------------------
    // Ativa por exatamente 1 ciclo de clock no instante em que o botão passa de 1 para 0
    assign pulso = (pb_prev == 1'b1) && (pb_stable == 1'b0);

endmodule