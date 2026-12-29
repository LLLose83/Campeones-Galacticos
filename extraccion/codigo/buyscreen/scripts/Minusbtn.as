package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol74")]
   public dynamic class Minusbtn extends RollOutBtn
   {
      
      public function Minusbtn()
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

