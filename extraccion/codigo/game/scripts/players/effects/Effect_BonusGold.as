package players.effects
{
   import battle.Battle;
   
   public class Effect_BonusGold extends Effect
   {
      
      public function Effect_BonusGold(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _target = TARGET_ME;
         _inmediateConsumption = true;
         _affectsAt = Battle.STATE_UPDATE_ITEM_EFFECTS;
         _isconsumedAt = Battle.STATE_UPDATE_ITEM_EFFECTS;
      }
      
      override public function DoesEffect() : Boolean
      {
         if(_source == SOURCE_ITEM)
         {
            _chance = 100;
         }
         else
         {
            _chance = int(_effectData.chance);
         }
         return Math.random() <= _chance / 100;
      }
      
      override public function CalculateEffect() : void
      {
         if(_source == SOURCE_ITEM)
         {
            _effectCalculatedPower = _power;
            _hits = _baseHits + 1;
         }
      }
      
      override protected function Affect() : void
      {
         super.Affect();
         _battle.goldRewardBonus += _effectCalculatedPower;
      }
   }
}

