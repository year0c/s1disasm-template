using System;

namespace SonicRetro.SonLVL.API.S2NA
{
	public class Layout : LayoutFormatSeparate
	{
		public const int MaxChunkID = 319;

		private void ReadLayoutInternal(byte[] rawdata, ref ushort[,] layout)
		{
			int w = rawdata[0] + 1;
			int h = rawdata[1] + 1;
			layout = new ushort[w, h];
			for (int lr = 0; lr < h; lr++)
				for (int lc = 0; lc < w; lc++)
				{
					int i = 2 + (((lr * w) + lc) * 2);
					if (i + 1 >= rawdata.Length) return;
					layout[lc, lr] = (ushort)((rawdata[i] << 8) | rawdata[i + 1]);
				}
		}

		public override void ReadFG(byte[] rawdata, LayoutData layout)
		{
			ReadLayoutInternal(rawdata, ref layout.FGLayout);
		}

		public override void ReadBG(byte[] rawdata, LayoutData layout)
		{
			ReadLayoutInternal(rawdata, ref layout.BGLayout);
		}

		private void WriteLayoutInternal(ushort[,] layout, out byte[] rawdata)
		{
			int w = layout.GetLength(0);
			int h = layout.GetLength(1);
			if (w < 1 || w > 256 || h < 1 || h > 256)
				throw new ArgumentException("Layout size must be between 1x1 and 256x256.");
			rawdata = new byte[2 + (w * h * 2)];
			rawdata[0] = (byte)(w - 1);
			rawdata[1] = (byte)(h - 1);
			int c = 2;
			for (int lr = 0; lr < h; lr++)
				for (int lc = 0; lc < w; lc++)
				{
					ushort v = layout[lc, lr];
					if (v > MaxChunkID)
						throw new ArgumentOutOfRangeException("Chunk ID " + v + " exceeds the maximum of " + MaxChunkID + ".");
					rawdata[c++] = (byte)(v >> 8);
					rawdata[c++] = (byte)(v & 0xFF);
				}
		}

		public override void WriteFG(LayoutData layout, out byte[] rawdata)
		{
			WriteLayoutInternal(layout.FGLayout, out rawdata);
		}

		public override void WriteBG(LayoutData layout, out byte[] rawdata)
		{
			WriteLayoutInternal(layout.BGLayout, out rawdata);
		}

		public override bool IsResizable { get { return true; } }

		public override System.Drawing.Size MaxSize { get { return new System.Drawing.Size(256, 16); } }
	}
}
