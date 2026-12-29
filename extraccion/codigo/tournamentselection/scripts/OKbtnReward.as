package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol873")]
   public dynamic class OKbtnReward extends RollOutBtn
   {
      
      public function OKbtnReward()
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

