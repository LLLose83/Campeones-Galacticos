package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol96")]
   public dynamic class ContinueBtnMMenu extends RollOutBtn
   {
      
      public function ContinueBtnMMenu()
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

