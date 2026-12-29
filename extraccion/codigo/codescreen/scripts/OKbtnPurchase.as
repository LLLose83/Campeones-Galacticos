package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol36")]
   public dynamic class OKbtnPurchase extends RollOutBtn
   {
      
      public function OKbtnPurchase()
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

