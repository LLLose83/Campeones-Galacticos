package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol35")]
   public dynamic class OKbtn extends RollOutBtn
   {
      
      public function OKbtn()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

