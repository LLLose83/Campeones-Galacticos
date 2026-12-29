package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1041")]
   public dynamic class CloseBtnTeam extends RollOutBtn
   {
      
      public function CloseBtnTeam()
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

