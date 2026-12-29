package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol41")]
   public dynamic class ExitBtnHud extends RollOutBtn
   {
      
      public function ExitBtnHud()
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

