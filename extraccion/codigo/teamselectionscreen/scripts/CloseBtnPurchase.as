package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol11")]
   public dynamic class CloseBtnPurchase extends RollOutBtn
   {
      
      public function CloseBtnPurchase()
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

