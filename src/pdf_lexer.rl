%%{
  machine pdf_lexer;

  # Character classes
  sp = [ \t\r\n\f];
  dig = [0-9];
  sgn = '+' | '-';
  hx = [0-9a-fA-F];
  nm_char = [^ \t\r\n\f%()<>\[\]{}/];
  eol = '\n' | '\r\n' | '\r';

  # Actions
  action begin_token { @ts = p; }
  action emit_token { emit(@token_type) }

  action set_integer { @token_type = :integer }
  action set_real { @token_type = :real }
  action set_keyword { @token_type = :keyword }
  action set_name { @token_type = :name }
  action set_comment { @token_type = :comment }
  action set_dict_start { @token_type = :dict_start }
  action set_dict_end { @token_type = :dict_end }
  action set_array_start { @token_type = :array_start }
  action set_array_end { @token_type = :array_end }
  action set_lparen { @token_type = :lparen }
  action set_rparen { @token_type = :rparen }
  action set_slash { @token_type = :slash }
  action set_percent { @token_type = :percent }
  action set_R { @token_type = :R }

  integer = sgn? dig+ >begin_token %set_integer %emit_token;
  real = sgn? (dig+ '.' dig* | '.' dig+) >begin_token %set_real %emit_token;
  keyword = ('obj' | 'endobj' | 'stream' | 'endstream' | 'xref' | 'trailer' | 'startxref' | 'null' | 'true' | 'false') >begin_token %set_keyword %emit_token;
  name = '/' (nm_char+ | '#' hx hx) >begin_token %set_name %emit_token;
  comment = '%' [^\r\n]* eol >begin_token %set_comment %emit_token;
  dict_start = '<<' >begin_token %set_dict_start %emit_token;
  dict_end = '>>' >begin_token %set_dict_end %emit_token;
  array_start = '[' >begin_token %set_array_start %emit_token;
  array_end = ']' >begin_token %set_array_end %emit_token;
  lparen = '(' >begin_token %set_lparen %emit_token;
  rparen = ')' >begin_token %set_rparen %emit_token;
  slash = '/' >begin_token %set_slash %emit_token;
  percent = '%' >begin_token %set_percent %emit_token;
  R = 'R' >begin_token %set_R %emit_token;

  main := |*
    sp;
    integer;
    real;
    keyword;
    name;
    comment;
    dict_start;
    dict_end;
    array_start;
    array_end;
    lparen;
    rparen;
    slash;
    percent;
    R;
    '<';
    '>';
  *|;
}%%

class PdfLexer
  %% write data;

  def initialize(data)
    @data = data
    @p = 0
    @pe = data.length
    @eof = @pe
    @ts = nil
    @te = nil
    @act = 0
    @token_type = :unknown
    
    %% write init;
  end

  def tokenize(&block)
    @block = block
    %% write exec;
  end
  
  private
  
  def emit(type)
    value = @data[@ts...@te]
    @block.call(type, value) if @block
  end
end