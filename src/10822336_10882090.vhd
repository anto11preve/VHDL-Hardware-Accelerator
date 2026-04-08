library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity project_reti_logiche is 
    Port ( i_clk   : in std_logic; 
           i_rst   : in std_logic; 
           i_start : in std_logic; 
           i_add   : in std_logic_vector(15 downto 0); 
           o_done  : out std_logic; 
           o_mem_addr : out std_logic_vector(15 downto 0); 
           i_mem_data : in std_logic_vector(7 downto 0); 
           o_mem_data : out std_logic_vector(7 downto 0); 
           o_mem_we   : out std_logic; 
           o_mem_en   : out std_logic); 
end project_reti_logiche; 


architecture Behavioral of project_reti_logiche is
    
    -- FSM Signals (Selects and enable)
    --type state_type is (S1, S2, S3, S4, S5, S6, S7, S8, S9, S10, S11, S12, S13, S14, S15, T1, T2, T3, T4, T5, T6, T7, T8, Q7, Q9, Q14, Q15, W1, W2, W3 );
    type state_type is (I, S1, S2, S3, S4, S5, C1_3, C1_5, C2, C3_3, C3_5, C4, C5, C6, C7, C8_3, C8_5, C9_3, C9_5, T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, D);
    
    signal next_state, current_state: state_type;

    
    signal w_sel: std_logic;    
    signal c_sel: std_logic;
    signal w_enable : std_logic;
    signal c_enable : std_logic;
    signal d_load : std_logic;
    signal p_load : std_logic;
    signal s_load : std_logic;
    signal k_sel: std_logic;
    signal k_res: std_logic;
    signal k_load: std_logic;
    signal sum_load: std_logic;
    signal w_addr_load: std_logic;
    signal w_addr_init_sel: std_logic;
    signal offset_sel: std_logic;
    signal r_addr_init_sel: std_logic;
    signal r_addr_load: std_logic;
    signal we_sel: std_logic;
    signal o_read_done: std_logic;
    signal o_write_done: std_logic;
    
    
    
    -- S reg 
    signal s_reg : std_logic;
    
    -- K reg and circuits
    signal s_ksel_out : STD_LOGIC_VECTOR (15 downto 0);
    signal s_kres_out : STD_LOGIC_VECTOR (15 downto 0);
    signal k_reg : STD_LOGIC_VECTOR (15 downto 0);
    
    -- MUX W-Register e C-Register
    signal w_in: STD_LOGIC_VECTOR (7 downto 0);
    signal c_in: STD_LOGIC_VECTOR (7 downto 0);

    -- Segnali W-Register
    signal s_w1 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_w2 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_w3 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_w4 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_w5 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_w6 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_w7 : STD_LOGIC_VECTOR (7 downto 0);
    
    -- Segnali C-Register
    signal s_c1 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_c2 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_c3 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_c4 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_c5 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_c6 : STD_LOGIC_VECTOR (7 downto 0);
    signal s_c7 : STD_LOGIC_VECTOR (7 downto 0);
    
    
    signal s_mul_1 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_mul_2 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_mul_3 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_mul_4 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_mul_5 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_mul_6 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_mul_7 : STD_LOGIC_VECTOR(15 downto 0);
    
    signal p1_reg : STD_LOGIC_VECTOR (15 downto 0);
    signal p2_reg : STD_LOGIC_VECTOR (15 downto 0);
    signal p3_reg : STD_LOGIC_VECTOR (15 downto 0);
    signal p4_reg : STD_LOGIC_VECTOR (15 downto 0);
    signal p5_reg : STD_LOGIC_VECTOR (15 downto 0);
    signal p6_reg : STD_LOGIC_VECTOR (15 downto 0);
    signal p7_reg : STD_LOGIC_VECTOR (15 downto 0);
    
    signal s_sum : STD_LOGIC_VECTOR(18 downto 0);
    signal sum_reg : STD_LOGIC_VECTOR(18 downto 0);
    
    signal s_shift4 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_shift6 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_shift8 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_shift10 : STD_LOGIC_VECTOR(15 downto 0);

    
    signal s_par_conv1 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_par_conv2 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_par_conv3 : STD_LOGIC_VECTOR(15 downto 0);
    signal s_par_conv4 : STD_LOGIC_VECTOR(15 downto 0);
    
    signal s_par_conv1_prime : STD_LOGIC_VECTOR(15 downto 0);
    signal s_par_conv3_prime : STD_LOGIC_VECTOR(15 downto 0);
    
    
    signal d1_reg : STD_LOGIC_VECTOR (15 downto 0);
    signal d2_reg : STD_LOGIC_VECTOR (15 downto 0);
    signal d3_reg : STD_LOGIC_VECTOR (15 downto 0);
    signal d4_reg : STD_LOGIC_VECTOR (15 downto 0);
    
    
    signal s_conv : STD_LOGIC_VECTOR(15 downto 0);
    signal conv_out : STD_LOGIC_VECTOR(7 downto 0);
    
    
    -- Memory address signals
    
    signal w_adder : STD_LOGIC_VECTOR(15 downto 0);
    signal w_addr_init : STD_LOGIC_VECTOR(15 downto 0);
    signal w_addr_reg : STD_LOGIC_VECTOR(15 downto 0);
    signal offset_sel_out : STD_LOGIC_VECTOR(15 downto 0);
    signal r_addr_init_sel_out : STD_LOGIC_VECTOR(15 downto 0);
    signal r_addr_reg : STD_LOGIC_VECTOR(15 downto 0);
    
    
-- ////////////////////////////////////////////////////////////////////

begin
   
  
   
   
   -- //////////////////////// MEMORY ADDRESS ///////////////////////////
   
   --Block_1-
   w_adder <= std_logic_vector(unsigned(i_add) + unsigned(k_reg) + to_unsigned(17, w_adder'length));
   
   --Block_2-
   with w_addr_init_sel select
       w_addr_init <= w_adder when '1',
                      std_logic_vector(unsigned(w_addr_reg) + 1) when '0',
                      (others => 'X') when others;
                      
                      
    --Block_3-                  
    process(i_clk, i_rst)
    begin
         if i_rst = '1' then
             w_addr_reg <= (others => '0');
             
         elsif rising_edge(i_clk) then
             if w_addr_load = '1' then
                 w_addr_reg <= w_addr_init;
             end if;
         end if;
     end process;  
   
   
   --Block_4-
    with offset_sel select
          offset_sel_out <= std_logic_vector(to_unsigned(1, offset_sel_out'length)) when '0',
                               std_logic_vector(to_unsigned(8, offset_sel_out'length)) when '1',
                               (others => 'X') when others;
                        

   --Block_5-
   with r_addr_init_sel select
          r_addr_init_sel_out <= std_logic_vector(unsigned(offset_sel_out) + unsigned(r_addr_reg)) when '0',
                                 i_add  when '1',
                                 (others => 'X') when others;
                  
    --Block_6-                     
    process(i_clk, i_rst)
     begin
          if i_rst = '1' then
              r_addr_reg <= (others => '0');
              
          elsif rising_edge(i_clk) then
              if r_addr_load = '1' then
                  r_addr_reg <= r_addr_init_sel_out;
              end if;
          end if;
      end process;                    


   --Block_7-
   with we_sel select
             o_mem_addr <= w_addr_reg when '1',
                           r_addr_reg when '0',
                           (others => 'X') when others;
 
   --Block_8-
   process(w_adder, r_addr_reg)
   begin
      if w_adder=r_addr_reg then
          o_read_done <= '1';
      else
          o_read_done <= '0';
      end if;
   end process;
   
   --Block_9-
   process(w_adder, w_addr_reg)
   begin
      if unsigned(k_reg) + unsigned(w_adder) = unsigned(w_addr_reg) then
          o_write_done <= '1';
      else
          o_write_done <= '0';
      end if;
   end process;
   
   
   -- ////////////////////////// MEMORY DATA //////////////////////////// 
   
   --Block_10-Registro S
   process(i_clk, i_rst)
   begin
       if i_rst = '1' then
           s_reg <= '0';
           
       elsif rising_edge(i_clk) then
           if s_load = '1' then
               s_reg <= i_mem_data(0);
           end if;
       end if;
   end process;  



    -- Processing K
    
    --Block_11-
    with k_sel select
        s_ksel_out <= std_logic_vector( shift_left(unsigned("00000000" & i_mem_data), 8)) when '0',
                      "00000000" & i_mem_data when '1',
                      (others => 'X') when others;
    --Block_12
    with k_res select
           s_kres_out <= std_logic_vector(unsigned(s_ksel_out) + unsigned(k_reg)) when '0',
                          (others => '0') when '1',
                          (others => 'X') when others;
    
    --Block_13
    process(i_clk, i_rst)
    begin
        if i_rst = '1' then
            k_reg <= (others => '0');
            
        elsif rising_edge(i_clk) then
            if k_load = '1' then
                k_reg <= s_kres_out;
            end if;
        end if;
    end process;  




   -- MUX Shift Registers
   --Block_14
   with c_sel select
       c_in <= (others => '0') when '0',
           i_mem_data when '1',
           (others => 'X') when others;

    --Block_15
    with w_sel select
        w_in <= (others => '0') when '0',
                i_mem_data when '1',
                (others => 'X') when others;



    --Block_16-W-Register
    process(i_clk, i_rst)
    begin
        if i_rst = '1' then
            s_w1 <= (others => '0');
            s_w2 <= (others => '0');
            s_w3 <= (others => '0');
            s_w4 <= (others => '0');
            s_w5 <= (others => '0');
            s_w6 <= (others => '0');
            s_w7 <= (others => '0');
            
        elsif rising_edge(i_clk) then
            if w_enable = '1' then
                s_w7 <= w_in;
                s_w6 <= s_w7;
                s_w5 <= s_w6;
                s_w4 <= s_w5;
                s_w3 <= s_w4;
                s_w2 <= s_w3;
                s_w1 <= s_w2;
            end if;
        end if;
    end process;
    

    --Block_17-C-Register
    process(i_clk, i_rst)
    begin
        if i_rst = '1' then
            s_c1 <= (others => '0');
            s_c2 <= (others => '0');
            s_c3 <= (others => '0');
            s_c4 <= (others => '0');
            s_c5 <= (others => '0');
            s_c6 <= (others => '0');
            s_c7 <= (others => '0');
            
        elsif rising_edge(i_clk) then
            if c_enable = '1' then
                s_c7 <= c_in;
                s_c6 <= s_c7;
                s_c5 <= s_c6;
                s_c4 <= s_c5;
                s_c3 <= s_c4;
                s_c2 <= s_c3;
                s_c1 <= s_c2;
            end if;
        end if;
    end process;
    
   

    
   --Block_18- 
   s_mul_1 <= std_logic_vector(signed(s_w1) * signed(s_c1));
   s_mul_2 <= std_logic_vector(signed(s_w2) * signed(s_c2));
   s_mul_3 <= std_logic_vector(signed(s_w3) * signed(s_c3));
   s_mul_4 <= std_logic_vector(signed(s_w4) * signed(s_c4));
   s_mul_5 <= std_logic_vector(signed(s_w5) * signed(s_c5));
   s_mul_6 <= std_logic_vector(signed(s_w6) * signed(s_c6));
   s_mul_7 <= std_logic_vector(signed(s_w7) * signed(s_c7));
   
   
   --Block_19-Registro P
   process(i_clk, i_rst)
   begin
       if i_rst = '1' then
           p1_reg <= (others => '0');
           p2_reg <= (others => '0');
           p3_reg <= (others => '0');
           p4_reg <= (others => '0');
           p5_reg <= (others => '0');
           p6_reg <= (others => '0');
           p7_reg <= (others => '0');
           
       elsif rising_edge(i_clk) then
           if p_load = '1' then
              p1_reg <= s_mul_1;
              p2_reg <= s_mul_2;
              p3_reg <= s_mul_3;
              p4_reg <= s_mul_4;
              p5_reg <= s_mul_5;
              p6_reg <= s_mul_6;
              p7_reg <= s_mul_7;
           end if;
       end if;
   end process;  
   
   
   --Block_20-Somma e Shift
   s_sum <=  std_logic_vector(resize(signed(p1_reg), 19) +
                             resize(signed(p2_reg), 19) +
                             resize(signed(p3_reg), 19) +
                             resize(signed(p4_reg), 19) +
                             resize(signed(p5_reg), 19) +
                             resize(signed(p6_reg), 19) +
                             resize(signed(p7_reg), 19));

   
   
  --Block_21-Registro sum
   process(i_clk, i_rst)
      begin
          if i_rst = '1' then
              sum_reg <= (others => '0');
              
          elsif rising_edge(i_clk) then
              if sum_load = '1' then
                  sum_reg <= s_sum;
              end if;
          end if;
   end process;
   
   --Block_22-Shift 
      s_shift4 <= std_logic_vector(resize(shift_right(signed(sum_reg), 4), 16));
      s_shift6 <= std_logic_vector(resize(shift_right(signed(sum_reg), 6), 16));
      s_shift8 <= std_logic_vector(resize(shift_right(signed(sum_reg), 8), 16));
      s_shift10 <= std_logic_vector(resize(shift_right(signed(sum_reg), 10), 16));
   
   

    --Block_23-???
    s_par_conv1 <= std_logic_vector(signed(s_shift4) + signed(resize(unsigned(sum_reg(18 downto 18)), 16)));
    s_par_conv2 <= std_logic_vector(signed(s_shift6) + signed(resize(unsigned(sum_reg(18 downto 18)), 16)));
    s_par_conv3 <= std_logic_vector(signed(s_shift8) + signed(resize(unsigned(sum_reg(18 downto 18)), 16)));
    s_par_conv4 <= std_logic_vector(signed(s_shift10) + signed(resize(unsigned(sum_reg(18 downto 18)), 16)));
   
   --Block_24-
   with s_reg select
       s_par_conv1_prime <= (others => '0') when '1',
       s_par_conv1 when '0',
       (others => 'X') when others;
       
   --Block_25- 
   with s_reg select
       s_par_conv3_prime <= (others => '0') when '1',
       s_par_conv3 when '0',
       (others => 'X') when others;
           
   
   --Block_26-Registro d
   process(i_clk, i_rst)
   begin
       if i_rst = '1' then
           d1_reg <= (others => '0');
           d2_reg <= (others => '0');
           d3_reg <= (others => '0');
           d4_reg <= (others => '0');
           
       elsif rising_edge(i_clk) then
           if d_load = '1' then
               d1_reg <= s_par_conv1_prime;
               d2_reg <= s_par_conv2;
               d3_reg <= s_par_conv3_prime;
               d4_reg <= s_par_conv4;
           end if;
       end if;
   end process;   
   
   --Block_27-Calcolo conv
    s_conv <= std_logic_vector(signed(d1_reg) + signed(d2_reg) + signed(d3_reg) + signed(d4_reg));
   
   
   
   --Block_28-Saturazione a 127 e -128
    process(s_conv)
    begin
        if signed(s_conv) > 127 then
            
            conv_out <= "01111111"; 
        elsif signed(s_conv) < -128 then
            
            conv_out <= "10000000"; 
        else
            
            conv_out <= s_conv(7 downto 0);  
        end if;
    end process;

    o_mem_data <= conv_out;
    
    -- /////////////////////////// MACCHINA A STATI /////////////////////////////
    
    
    
    state_reg: process(i_clk, i_rst)
    begin
        if i_rst = '1' then
            current_state <= I;
        elsif rising_edge(i_clk) then
            current_state <= next_state;
        end if;
    end process;
    
    
    
    next_state_func: process(current_state, i_start, i_rst, s_reg, o_read_done, o_write_done)
    begin 
        next_state <= current_state;
        case current_state is 
            --I è il vecchio S1
            --I stato di Idle dove attende start con reset abbassato
            when I => 
                if i_start='1' and i_rst='0' then
                    next_state <= S1;
                end if;
            --S(i) è il vecchio S(i+1) 
            --S stati di caricamento di K e S
            when S1 =>
                next_state <= S2;    
            when S2 =>
                next_state <= S3;
            when S3 =>
                next_state <= S4;
            when S4 =>
                next_state <= S5;
            when S5 =>
                if s_reg='0' then
                    next_state <= C1_3;
                else 
                    next_state <= C1_5;
                end if;
            --Nel caso di stati combacianti tra filtro 3 e 5, C(i) è il vecchio S(i+6)
            --Nel caso di stati diversi tra filtro 3 e 5, C(i)_3 è il vecchio S(i+6), mentre C(i)_5 è il vecchio Q(i+6)
            --C sono gli stati di caricamento dei coefficenti del filtro dell'ordine specificato in S
            when C1_3 =>
                next_state <= C2;
            when C1_5 =>
                next_state <= C2;
            when C2 =>
                if s_reg='0' then
                    next_state <= C3_3;
                else 
                    next_state <= C3_5;
                end if;
                
            when C3_3 =>
                next_state <= C4;
                
            when C3_5 =>
                next_state <= C4;                
            when C4 =>
                next_state <= C5;
            when C5 =>
                next_state <= C6;
            when C6 =>
                next_state <= C7;
            when C7 =>
                if s_reg='0' then
                    next_state <= C8_3;
                else 
                    next_state <= C8_5;
                end if;

            when C8_3 =>
                next_state <= C9_3;
                
            when C8_5 =>
                next_state <= C9_5; 
                                   
            when C9_3 =>
                next_state <= T1;
                
            when C9_5 =>
                next_state <= T1;
                
            --I tre stati W1,W2,W3 sono stati accorpati ai T
            --T1 è rimasto invariato
            --T(i)=W(i-1)_old per i=2,3,4
            --T(i)=T(i+3)_old per i=5,..,9
            --D=T8_old
            
            when T1 =>
                next_state <= T2;
            when T2 =>
                next_state <= T3;
            when T3 =>
                next_state <= T4;
            when T4 =>
                    next_state <= T5;
            when T5 => 
                next_state <= T6;
            when T6 => 
                next_state <= T7;
            when T7 => 
                next_state <= T8;
            when T8 => 
                if o_read_done='0' then
                    next_state <= T7;
                else 
                    next_state <= T9;
                end if;
            when T9 => 
                if o_write_done='0' then
                    next_state <= T10;
                else 
                    next_state <= D;
                end if;
            when T10 => 
                next_state <= T9;
            when D => 
                if i_start='0' then
                    next_state <= I;
                end if;
        end case;
    end process;
    
    
    
    
    exit_func: process(current_state)
    begin
        
            w_sel           <= '0';
            c_sel           <= '0';
            w_enable        <= '0';
            c_enable        <= '0';
            d_load          <= '0';
            p_load          <= '0';
            s_load          <= '0';
            k_sel           <= '0';
            k_res           <= '0';
            k_load          <= '0';
            sum_load        <= '0';
            w_addr_load     <= '0';
            w_addr_init_sel <= '0';
            offset_sel      <= '0';
            r_addr_init_sel <= '0';
            r_addr_load     <= '0';
            we_sel          <= '0'; 
            o_mem_en        <= '0';
            o_mem_we        <= '0';
            o_done          <= '0';
            
            
            case current_state is
                
                --when S1 =>
                when I =>    
                    r_addr_init_sel <= '1';
                    r_addr_load     <= '1';
                    k_res           <= '1';
                    k_load          <= '1';
    
                --when S2 =>
                when S1 =>  
                    r_addr_load     <= '1';
                    w_enable        <= '1';
                    o_mem_en        <= '1';
                    
                --when S3 =>
                when S2 =>    
                    r_addr_load     <= '1';
                    k_load          <= '1';
                    w_enable        <= '1';
                    o_mem_en        <= '1';

                  
                --when S4 =>
                when S3 =>    
                    k_sel           <= '1';
                    k_load          <= '1'; 
                    w_enable        <= '1';
                    o_mem_en        <= '1';

                    
                --when S5 =>
                when S4 =>    
                    s_load          <= '1';
                
                --when S6 =>
                when S5 =>
                    w_addr_init_sel <= '1';
                    w_addr_load     <= '1';
    
                --when S7 =>
                when C1_3 =>

                    r_addr_load     <= '1';
                    
                --when Q7 =>
                when C1_5 =>    
                    offset_sel      <= '1'; 
                    r_addr_load     <= '1';
                    
                    
                --when S8 =>
                when C2 =>
                    r_addr_load     <= '1';
                    o_mem_en        <= '1';
                
                --when S9 =>
                when C3_3 =>    
                    r_addr_load     <= '1';
                    c_enable        <= '1'; 
                    o_mem_en        <= '1';

                
                --when Q9 =>
                when C3_5 =>    
                    r_addr_load     <= '1'; 
                    c_sel           <= '1';
                    c_enable        <= '1'; 
                    o_mem_en        <= '1';
                
                --when S10 =>
                when C4 =>    
                    r_addr_load     <= '1';
                    c_sel           <= '1';
                    c_enable        <= '1';
                    o_mem_en        <= '1';
                
                --when S11 =>
                when C5 =>    
                    r_addr_load     <= '1';
                    c_sel           <= '1';
                    c_enable        <= '1';                  
                    o_mem_en        <= '1';

                
                --when S12 =>
                when C6 =>    
                    r_addr_load     <= '1';
                    c_sel           <= '1';
                    c_enable        <= '1';
                    o_mem_en        <= '1';
                
                --when S13 =>
                when C7 =>
                   
                    r_addr_load     <= '1';
                    c_sel           <= '1';
                    c_enable        <= '1';
                    o_mem_en        <= '1';
                
                --when S14 =>
                when C8_3 =>
                    
                    offset_sel      <= '1';
                    r_addr_load     <= '1';
                    c_sel           <= '1';
                    c_enable        <= '1';
                    o_mem_en        <= '1';
                
                --when Q14 =>
                when C8_5 =>    
                    r_addr_load     <= '1';
                    c_sel           <= '1';
                    c_enable        <= '1';
                    o_mem_en        <= '1';
                
                --when S15 =>
                when C9_3 =>    
                    r_addr_load     <= '1';
                    c_enable        <= '1';
                    o_mem_en        <= '1';
                
    
                --when Q15 =>
                when C9_5 =>    
                    r_addr_load     <= '1';
                    c_sel           <= '1';
                    c_enable        <= '1';
                    o_mem_en        <= '1';
                
                when T1 =>
                   
                    w_sel           <= '1';
                    w_enable        <= '1';
                    r_addr_load     <= '1';
                    o_mem_en        <= '1';

                when T2 =>
                   
                    w_sel           <= '1';
                    w_enable        <= '1';
                    r_addr_load     <= '1';
                    o_mem_en        <= '1';
                    
                when T3 =>
                       
                    w_sel           <= '1';
                    w_enable        <= '1';
                    r_addr_load     <= '1';
                    o_mem_en        <= '1';
                    
                when T4 =>
                       
                    w_sel           <= '1';
                    w_enable        <= '1';
                    r_addr_load     <= '1';
                    o_mem_en        <= '1';

                    
                when T5 =>
                    
                    w_sel           <= '1';
                    w_enable        <= '1';
                    p_load          <= '1';
                    --r_addr_load     <= '1';
                    --o_mem_en        <= '1';
                    
                when T6 =>
                    
                    --w_sel           <= '1';
                    --w_enable        <= '1';
                    sum_load        <= '1';
                    
                when T7 =>
                    
                    p_load          <= '1';
                    d_load          <= '1';
                    r_addr_load     <= '1';
                    o_mem_en        <= '1';
                    
                when T8 =>
                    w_sel           <= '1';
                    w_enable        <= '1';                    
                    sum_load        <= '1';
                    w_addr_load     <= '1';
                    we_sel          <= '1';
                    o_mem_we        <= '1';
                    o_mem_en        <= '1'; 
                    
    
                when T9 =>
                   
                    p_load          <= '1';
                    d_load          <= '1';
                    
                when T10 =>
                    
                    w_enable        <= '1';
                    sum_load        <= '1';
                    w_addr_load     <= '1';
                    we_sel          <= '1';
                    o_mem_we        <= '1';
                    o_mem_en        <= '1';
    
                when D =>
                    o_done          <= '1';
    
                when others =>
                    null;
            end case;
        end process;
       
end Behavioral;