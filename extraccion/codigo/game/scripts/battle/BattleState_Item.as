package battle
{
   import players.aliens.Alien;
   import players.effects.Effect;
   import players.items.Item;
   
   public class BattleState_Item extends BattleState
   {
      
      private const STATE_PROCESSING:int = 1;
      
      private var _item:Item;
      
      private var _state:int;
      
      private var _alienTarget:Alien;
      
      public function BattleState_Item(param1:Battle)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         this._item = _battle.itemUsed;
         this._state = this.STATE_PROCESSING;
      }
      
      override public function Update(param1:int) : void
      {
         switch(this._state)
         {
            case this.STATE_PROCESSING:
               this._state = -1;
               this.ProcessItem();
         }
      }
      
      private function ProcessItem() : void
      {
         var _loc1_:Vector.<Effect> = null;
         _loc1_ = this._item.GenerateEffects();
         if(_battle.activePlayerNumber == 1)
         {
            _battle.GetPlayer().inventory.UseItem(this._item.id);
         }
         else
         {
            _battle.GetAIPlayer().inventory.UseItem(this._item.id);
         }
         if(_loc1_ != null)
         {
            _battle.SetNewEffectsToProcess(_loc1_);
            _battle.SetState(Battle.STATE_UPDATE_ITEM_EFFECTS);
         }
         else
         {
            this.ProcessItemWithNoEffects();
         }
      }
      
      private function ProcessItemWithNoEffects() : void
      {
         switch(this._item.id)
         {
            case Item.ITEM_SWITCH:
               _battle.battleHUD.SetUpForItemSwap();
               _battle.SwapAlien(_battle.activePlayerNumber,_battle.itemTargetIndex);
               break;
            case Item.ITEM_SWITCH_E:
               _battle.battleHUD.SetUpForItemSwap();
               _battle.SwapRandomEnemyAlien();
         }
      }
      
      override public function Destroy() : void
      {
         _battle = null;
         this._alienTarget = null;
         this._item = null;
      }
   }
}

