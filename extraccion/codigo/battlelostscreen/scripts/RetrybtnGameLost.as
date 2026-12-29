package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol52")]
   public dynamic class RetrybtnGameLost extends RollOutBtn
   {
      
      public function RetrybtnGameLost()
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

