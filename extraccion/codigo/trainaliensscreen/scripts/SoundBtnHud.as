package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1086")]
   public dynamic class SoundBtnHud extends RollOutBtn
   {
      
      public function SoundBtnHud()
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

