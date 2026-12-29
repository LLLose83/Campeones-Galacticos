package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1068")]
   public dynamic class PlayBtnTraining extends RollOutBtn
   {
      
      public function PlayBtnTraining()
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

