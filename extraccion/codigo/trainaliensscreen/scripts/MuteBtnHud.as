package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1077")]
   public dynamic class MuteBtnHud extends RollOutBtn
   {
      
      public function MuteBtnHud()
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

