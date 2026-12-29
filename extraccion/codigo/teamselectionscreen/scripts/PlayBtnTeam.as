package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1091")]
   public dynamic class PlayBtnTeam extends RollOutBtn
   {
      
      public function PlayBtnTeam()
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

