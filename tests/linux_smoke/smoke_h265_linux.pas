{ Linux / POSIX console smoke test for Z-H265.
  Encodes 4 synthetic 128x128 frames (YUV420 planar, QP 26, IDR per frame) with
  TH265Encoder, decodes each access unit back with TH265Decoder and compares the
  decoded luma plane with the source pattern. Runs three thread modes:
  single slice, fixed 4 slices, AutoThreads. Exit code 0 when all pass. }
program smoke_h265_linux;
{$IFDEF FPC}{$MODE delphi}{$H+}{$ENDIF}
uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils, H265.Types, H265.Encoder, H265.Decoder;

const
  W = 128; H = 128; NF = 4; QP = 26;

function RunCase(const tag: string; threadCount: Integer; autoThreads: Boolean): Boolean;
var
  enc: TH265Encoder;
  dec: TH265Decoder;
  img, pic: TPlanarImage;
  data: TBytes;
  f, x, y: Integer;
  diff, d: Int64;
  avg: Double;
  total: Int64;
begin
  Result := False;
  enc := TH265Encoder.Create(W, H, QP);
  dec := TH265Decoder.Create;
  img := TPlanarImage.Create(W, H);
  total := 0;
  try
    enc.ThreadCount := threadCount;
    enc.AutoThreads := autoThreads;
    diff := 0; d := 0;
    for f := 0 to NF - 1 do
      begin
        for y := 0 to H - 1 do
          for x := 0 to W - 1 do
            img.Y.Data[y * img.Y.Stride + x] := Byte((x * 3 + y * 2 + f * 17) and $FF);
        for y := 0 to (H div 2) - 1 do
          for x := 0 to (W div 2) - 1 do
            begin
              img.U.Data[y * img.U.Stride + x] := 128;
              img.V.Data[y * img.V.Stride + x] := 128;
            end;
        data := enc.EncodeIDR(img);
        if Length(data) = 0 then
          begin
            WriteLn('[', tag, '] frame ', f, ': encoder returned no data');
            Exit;
          end;
        Inc(total, Length(data));
        pic := dec.Decode(data);
        if pic = nil then
          begin
            WriteLn('[', tag, '] frame ', f, ': decode returned nil');
            Exit;
          end;
        if (pic.Width <> W) or (pic.Height <> H) then
          begin
            WriteLn('[', tag, '] wrong decoded size ', pic.Width, 'x', pic.Height);
            pic.Free;
            Exit;
          end;
        for y := 0 to H - 1 do
          for x := 0 to W - 1 do
            begin
              Inc(diff, Abs(Integer(pic.Y.Data[y * pic.Y.Stride + x]) - Integer(Byte((x * 3 + y * 2 + f * 17) and $FF))));
              Inc(d);
            end;
        pic.Free;
      end;
    avg := diff / d;
    WriteLn(Format('[%s] %d frames, threads=%d maxThreads=%d workers=%d lastSlices=%d bytes=%d mean|dY|=%.2f DbgExportMs=%.4f', [
      tag, NF, enc.ThreadCount, enc.MaxThreadCount, enc.WorkersCreated, enc.LastSliceCount, total, avg, dec.DbgExportMs]));
    Result := avg < 40;
  finally
    img.Free;
    dec.Free;
    enc.Free;
  end;
end;

var
  ok: Boolean;
begin
  ok := RunCase('single', 1, False) and RunCase('fixed4', 4, False) and RunCase('auto', 1, True);
  if ok then
    WriteLn('H265 LINUX ROUNDTRIP PASS')
  else
    begin
      WriteLn('H265 LINUX ROUNDTRIP FAIL');
      Halt(1);
    end;
end.